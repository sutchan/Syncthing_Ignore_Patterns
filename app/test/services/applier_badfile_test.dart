/// BUG-3 regression: a single unreadable target must not abort the batch.
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:syncthing_ignore_gui/models/manifest.dart';
import 'package:syncthing_ignore_gui/services/applier.dart';
import 'package:syncthing_ignore_gui/services/rules_source.dart';

void main() {
  test('applyRules counts a bad file and continues the batch', () async {
    final dir = Directory.systemTemp.createTempSync('apply_badfile');
    try {
      final source = File(p.join(dir.path, 'source.stignore'))
        ..writeAsStringSync('NEW');
      final badDir = Directory(p.join(dir.path, 'bad'))..createSync();
      final bad = File(p.join(badDir.path, '.stignore'))
        ..writeAsBytesSync([0xFF, 0xFE, 0x00]); // invalid UTF-8
      final goodDir = Directory(p.join(dir.path, 'good'))..createSync();
      final good = File(p.join(goodDir.path, '.stignore'))
        ..writeAsStringSync('OLD');
      final manifest = Manifest(
        version: '1.0',
        scannedAt: '',
        roots: [],
        files: [
          for (final f in [bad, good])
            StignoreRecord(
                path: f.path, size: 0, lastWriteUtc: '', foundAtUtc: ''),
        ],
      );

      final res = await applyRules(
        manifest: manifest,
        sourceContent: 'NEW',
        sourceHash: sha256OfString('NEW'),
        sourcePath: source.path,
        whatIf: false,
        force: false,
        backup: false,
        log: (m, l) {},
      );

      expect(res.errors, 1);
      expect(res.replaced, 1);
      expect(good.readAsStringSync(), 'NEW');
    } finally {
      dir.deleteSync(recursive: true);
    }
  });
}
