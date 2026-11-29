/// BUG-5 regression tests: checksum helpers, zip-slip guard and install gating.
library;

import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:syncthing_ignore_gui/services/update_installer.dart';

String _shaHex(List<int> bytes) =>
    sha256.convert(bytes).toString().toLowerCase();

void main() {
  test('checksum helpers parse only valid SHA256 digests', () {
    final digest = _shaHex([1, 2, 3]);
    expect(isSha256Hex(digest), isTrue);
    expect(isSha256Hex('abc'), isFalse);
    expect(releaseChecksumUrl('1.25.0'), endsWith('.zip.sha256'));
    expect(sha256FromChecksumBody('$digest  archive.zip'), digest);
    expect(sha256FromChecksumBody('no checksum here'), isNull);
  });

  test('buildUpdaterScript verifies SHA256 and guards against zip-slip', () {
    final digest = _shaHex([9, 8, 7]);
    final script = buildUpdaterScript(
      pid: 1,
      zipPath: r'C:\tmp\u.zip',
      appDirectory: r'C:\app',
      exePath: r'C:\app\app.exe',
      expectedSha256: digest,
    );
    expect(script, contains('Get-FileHash'));
    expect(script, contains(digest));
    expect(script, contains('zip slip blocked'));
    expect(script, contains('unsafe zip entry'));
  });

  test('verifyArchive accepts a matching digest and rejects a mismatch',
      () async {
    final dir = Directory.systemTemp.createTempSync('verify_hash');
    try {
      final archive = File(p.join(dir.path, 'u.zip'))
        ..writeAsBytesSync(zipMagic);
      final digest = _shaHex(zipMagic);
      expect(await verifyArchive(archive, digest), digest);
      await expectLater(
        verifyArchive(archive, _shaHex([0])),
        throwsA(isA<HttpException>()),
      );
      expect(archive.existsSync(), isFalse);
    } finally {
      dir.deleteSync(recursive: true);
    }
  });

  test('UpdateInstaller aborts on a publisher SHA256 mismatch', () async {
    final staging = Directory.systemTemp.createTempSync('upd_hash');
    final appDir = Directory.systemTemp.createTempSync('upd_hash_app');
    try {
      final exe = File(p.join(appDir.path, 'SyncthingIgnoreGUI.exe'))
        ..writeAsStringSync('fake');
      var launched = false;
      var exited = false;
      final installer = UpdateInstaller(
        stagingDirectory: staging,
        downloader: (uri, destination) =>
            destination.writeAsBytes(zipMagic, flush: true),
        checksumFetcher: (_) async => _shaHex([0, 0, 0]),
        launcher: (_) async => launched = true,
        exitApp: (_) => exited = true,
        executablePath: exe.path,
      );
      await expectLater(
        installer.install('1.25.0'),
        throwsA(isA<HttpException>()),
      );
      expect(launched, isFalse);
      expect(exited, isFalse);
    } finally {
      staging.deleteSync(recursive: true);
      appDir.deleteSync(recursive: true);
    }
  });

  test('UpdateInstaller installs when publisher SHA256 matches', () async {
    final staging = Directory.systemTemp.createTempSync('upd_hash_ok');
    final appDir = Directory.systemTemp.createTempSync('upd_hash_ok_app');
    try {
      final exe = File(p.join(appDir.path, 'SyncthingIgnoreGUI.exe'))
        ..writeAsStringSync('fake');
      final digest = _shaHex(zipMagic);
      var launched = '';
      var exited = false;
      final installer = UpdateInstaller(
        stagingDirectory: staging,
        downloader: (uri, destination) =>
            destination.writeAsBytes(zipMagic, flush: true),
        checksumFetcher: (_) async => digest,
        launcher: (path) async => launched = path,
        exitApp: (_) => exited = true,
        executablePath: exe.path,
      );
      await installer.install('1.25.0');
      expect(launched, isNotEmpty);
      expect(exited, isTrue);
      expect(File(launched).readAsStringSync(), contains(digest));
    } finally {
      staging.deleteSync(recursive: true);
      appDir.deleteSync(recursive: true);
    }
  });
}
