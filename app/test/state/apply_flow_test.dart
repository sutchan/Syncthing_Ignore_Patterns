import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:syncthing_ignore_gui/models/manifest.dart';
import 'package:syncthing_ignore_gui/services/ruleset_store.dart';
import 'package:syncthing_ignore_gui/services/settings_store.dart';
import 'package:syncthing_ignore_gui/state/app_state.dart';

/// Reports effective rules that differ from the bytes stored at
/// [primaryPath]. The flow reads content via [read] but must identify the
/// source file via the store path, which is what lets the flow-level test reach
/// the "target is the ruleset source itself" branch with differing hashes.
class _MismatchedRulesetStore extends RulesetStore {
  _MismatchedRulesetStore(String? directory, this.effectiveContent)
      : super(directory: directory);

  final String effectiveContent;

  @override
  Future<String?> read() async => effectiveContent;
}

/// Returns the rules once (for apply) then throws (for compliance refresh).
class _FailingOnSecondReadStore extends RulesetStore {
  _FailingOnSecondReadStore(String? directory, this.content)
      : super(directory: directory);

  final String content;
  int _reads = 0;

  @override
  Future<String?> read() async {
    if (_reads++ > 0) throw StateError('simulated compliance failure');
    return content;
  }
}

void main() {
  const rules = '//Version: 1.0.0\nRULE-A\nRULE-B\n';
  late Directory tmp;

  AppState newState() => AppState(
        settingsStore: SettingsStore(directory: tmp.path),
        rulesetStore: RulesetStore(directory: tmp.path),
        rulesetBundled: () async => rules,
      );

  setUp(() => tmp = Directory.systemTemp.createTempSync('apply_flow'));
  tearDown(() => tmp.deleteSync(recursive: true));

  String writeManifest(List<String> targets) {
    final file = File(p.join(tmp.path, 'paths.json'))
      ..writeAsStringSync(jsonEncode(Manifest(
        version: '1.0.0',
        scannedAt: 'now',
        roots: const [],
        files: [
          for (final t in targets)
            StignoreRecord(path: t, size: 0, lastWriteUtc: '', foundAtUtc: ''),
        ],
      ).toJson()));
    return file.path;
  }

  test('apply writes the effective rules into every manifest path', () async {
    final t1 = File(p.join(tmp.path, 'a.stignore'))..writeAsStringSync('OLD');
    final t2 = File(p.join(tmp.path, 'b.stignore'))..writeAsStringSync('OLD');

    final state = newState();
    state.manifestPath = writeManifest([t1.path, t2.path]);
    state.setBackup(false);

    await state.apply();

    expect(t1.readAsStringSync(), rules);
    expect(t2.readAsStringSync(), rules);
    expect(state.isBusy, isFalse);
    expect(state.summary, contains('2'));
  });

  test('apply honours preview mode (writes nothing)', () async {
    final t1 = File(p.join(tmp.path, 'a.stignore'))..writeAsStringSync('OLD');

    final state = newState();
    state.manifestPath = writeManifest([t1.path]);
    state.setPreview(true);

    await state.apply();

    expect(t1.readAsStringSync(), 'OLD');
  });

  test('apply never backs up the ruleset source file itself', () async {
    // Effective rules (what the flow applies) differ from the bytes currently
    // on disk at the ruleset path, so the hash check does not skip the record.
    const effectiveRules = '//Version: 2.0.0\nRULE-NEW\n';
    final store = _MismatchedRulesetStore(tmp.path, effectiveRules);
    final sourceFile = File(store.primaryPath)
      ..writeAsStringSync('OLD-ON-DISK');

    final state = AppState(
      settingsStore: SettingsStore(directory: tmp.path),
      rulesetStore: store,
      rulesetBundled: () async => effectiveRules,
    );
    state.setBackup(true);
    // The manifest lists the ruleset source file itself as a target.
    state.manifestPath = writeManifest([sourceFile.path]);

    await state.apply();

    // The source file is rewritten with the effective rules...
    expect(state.isBusy, isFalse);
    expect(sourceFile.readAsStringSync(), effectiveRules);
    // ...but it must never be backed up onto itself. This fails when the flow
    // passes the manifest path instead of the ruleset path as sourcePath.
    final backups = tmp
        .listSync()
        .whereType<File>()
        .where((f) => f.path.contains('.bak.'))
        .toList();
    expect(backups, isEmpty);
  });

  test('apply releases the busy flag when compliance refresh throws', () async {
    final target = File(p.join(tmp.path, 'a.stignore'))..writeAsStringSync('OLD');
    // The store succeeds for the apply's first read, then throws on the
    // second read made by refreshCompliance after the write.
    final store = _FailingOnSecondReadStore(tmp.path, rules);
    final state = AppState(
      settingsStore: SettingsStore(directory: tmp.path),
      rulesetStore: store,
      rulesetBundled: () async => rules,
    );
    state.manifestPath = writeManifest([target.path]);
    state.setBackup(false);

    await state.apply();

    expect(state.isBusy, isFalse);
    expect(state.status.toLowerCase(), contains('failed'));
    expect(state.logs.any((e) => e.level == 'error'), isTrue);
  });

  test('apply never rewrites the manifest without force', () async {
    final target = File(p.join(tmp.path, 'a.stignore'))..writeAsStringSync('OLD');
    final state = newState();
    state.manifestPath = writeManifest([target.path, p.join(tmp.path, 'gone')]);
    state.setBackup(false);
    final manifestPath = state.manifestPath;
    final before = File(manifestPath).readAsStringSync();

    await state.apply();

    expect(File(manifestPath).readAsStringSync(), before);
  });

  test('apply reports a missing manifest', () async {
    final state = newState();
    state.manifestPath = p.join(tmp.path, 'nope.json');

    await state.apply();

    expect(state.isBusy, isFalse);
    expect(state.logs.any((e) => e.level == 'error'), isTrue);
  });
}
