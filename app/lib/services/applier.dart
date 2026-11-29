/// Applies the standard `.stignore` rules to every path recorded in a manifest.
///
/// Mirrors the PowerShell `Start-ApplyJob` / `Limit-Backups` logic:
///  - skip files whose content already equals the source (SHA-256 compare),
///  - never back up the source file itself,
///  - back up with `<path>.bak.<timestamp>` before writing when backup is on,
///  - rotate `<path>.bak.*` to keep at most 3 newest,
///  - clean stale (source-deleted) paths only when [force] is set.
library;

import 'dart:io';

import 'package:path/path.dart' as p;

import '../models/manifest.dart';
import 'rules_source.dart';

/// `true` when [child] is [parent] or lives somewhere underneath it.
/// Comparison is case-insensitive (Windows paths).
bool _within(String parent, String child) {
  final np = parent.trim().toLowerCase();
  final nc = child.trim().toLowerCase();
  return nc == np ||
      nc.startsWith('$np${p.separator}') ||
      nc.startsWith('$np/');
}

/// Outcome counters for one Apply run.
class ApplyResult {
  const ApplyResult({
    this.replaced = 0,
    this.identicalCount = 0,
    this.cleaned = 0,
    this.errors = 0,
    this.cancelled = false,
  });

  final int replaced;
  final int identicalCount;
  final int cleaned;
  final int errors;

  /// `true` when the run stopped early because the caller cancelled it.
  final bool cancelled;

  @override
  String toString() => 'replaced=$replaced identical=$identicalCount '
      'cleaned=$cleaned errors=$errors cancelled=$cancelled';
}

/// Keeps at most [keep] newest `<base>.bak.*` files, deleting older extras.
///
/// [excludePath] marks one backup that must survive rotation (e.g. the source
/// of an in-progress restore); it is never deleted, even when it is the oldest.
/// Returns the number of files removed.
int limitBackups(String base, {int keep = 3, String? excludePath}) {
  final file = File(base);
  final parent = file.parent;
  if (!parent.existsSync()) return 0;
  final lastName = base.split(Platform.pathSeparator).last;
  final backups = parent
      .listSync()
      .whereType<File>()
      .where((f) => f.uri.pathSegments.last.startsWith('$lastName.bak.'))
      .where((f) => f.path != excludePath)
      .toList()
    ..sort((a, b) => a.lastModifiedSync().compareTo(b.lastModifiedSync()));

  var removed = 0;
  while (backups.length > keep) {
    final oldest = backups.removeAt(0);
    try {
      oldest.deleteSync();
      removed++;
    } on FileSystemException {
      // best-effort cleanup; ignore individual failures
    }
  }
  return removed;
}

/// Applies [sourceContent] (with [sourceHash]) to every record in [manifest].
///
/// [whatIf] = preview only; [force] = also clean stale paths; [backup] = back up
/// before writing. [log] receives a message and a level string ('info'/'warn'/
/// 'error'/'muted'). When [isCancelled] returns `true` the loop stops at the
/// next record and the result is flagged `cancelled`. Returns the outcome
/// counters.
Future<ApplyResult> applyRules({
  required Manifest manifest,
  required String sourceContent,
  required String sourceHash,
  required String sourcePath,
  required bool whatIf,
  required bool force,
  required bool backup,
  List<String>? skipRoots,
  bool Function()? isCancelled,
  void Function(int done, int total)? onProgress,
  required void Function(String message, String level) log,
}) async {
  var replaced = 0;
  var identicalCount = 0;
  var cleaned = 0;
  var errors = 0;
  var stopped = false;

  final timestamp =
      DateTime.now().toIso8601String().replaceAll(RegExp(r'[:.-]'), '').substring(0, 14);
  final sourceCanonical =
      File(sourcePath).absolute.resolveSymbolicLinksSyncSafe();

  final total = manifest.files.length;
  for (var index = 0; index < total; index++) {
    onProgress?.call(index, total);
    final rec = manifest.files[index];
    if (isCancelled?.call() ?? false) {
      stopped = true;
      break;
    }
    final target = File(rec.path);

    // Never rewrite `.stignore` files that belong to the tool itself
    // (e.g. the bundled rules next to the executable).
    if (skipRoots != null && skipRoots.any((r) => _within(r, target.path))) {
      log('skippedAppDir::${rec.path}', 'muted');
      continue;
    }

    if (!target.existsSync()) {
      // Stale path: only cleaned when force is requested.
      if (force) {
        log('cleanedStale::${rec.path}', 'warn');
        cleaned++;
      }
      continue;
    }

    // BUG-3: reading/decoding a single bad file (invalid UTF-8, locked file,
    // permission denied) must not abort the whole batch. Keep the read inside
    // the per-file guard so one failure is counted and the loop continues.
    try {
      final targetHash = sha256OfString(await target.readAsString());
      if (targetHash == sourceHash) {
        log('skippedSame::${rec.path}', 'muted');
        identicalCount++;
        continue;
      }

      final isSourceItself =
          sourceCanonical == target.absolute.resolveSymbolicLinksSyncSafe();
      if (whatIf) continue;

      if (backup && !isSourceItself) {
        final bak = '${rec.path}.bak.$timestamp';
        await target.copy(bak);
        log('wroteBackup::$bak', 'info');
        final removed = limitBackups(rec.path);
        if (removed > 0) {
          log('backupRemoved::$removed::${rec.path}', 'muted');
        }
      }
      await target.writeAsString(sourceContent);
      log('wroteTarget::${rec.path}', 'info');
      replaced++;
    } on Object catch (e) {
      // Covers FileSystemException plus FormatException from a bad encoding.
      log('errorWriting::${rec.path}::$e', 'error');
      errors++;
    }
  }

  return ApplyResult(
    replaced: replaced,
    identicalCount: identicalCount,
    cleaned: cleaned,
    errors: errors,
    cancelled: stopped,
  );
}

extension on File {
  /// Like [resolveSymbolicLinksSync] but returns the path unchanged on failure.
  String resolveSymbolicLinksSyncSafe() {
    try {
      return resolveSymbolicLinksSync();
    } on FileSystemException {
      return absolute.path;
    }
  }
}
