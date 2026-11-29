/// PowerShell updater script construction and release-archive URL helpers.
///
/// Kept separate from [UpdateInstaller] (the staging/launch flow) so the pure
/// string builders stay small and easy to unit-test in isolation.
library;

import 'package:path/path.dart' as p;

/// Direct download URL of the release archive published for [version].
///
/// [version] is assumed already validated by `isValidVersion`; only clean
/// digit-and-dot versions are interpolated, so the URL cannot embed a path
/// separator or `..` segment (path traversal).
String releaseAssetUrl(String version) =>
    'https://github.com/sutchan/Syncthing_Ignore_Patterns/releases/download/'
    'v$version/SyncthingIgnoreGUI-v$version-windows-x64.zip';

/// Largest update archive accepted; guards against a runaway download.
const int maxReleaseZipBytes = 200 * 1024 * 1024;

/// The zip local-file-header magic (`PK\x03\x04`).
const List<int> zipMagic = [0x50, 0x4B, 0x03, 0x04];

/// `true` when [bytes] start with the zip local-file-header magic.
bool looksLikeZip(List<int> bytes) {
  if (bytes.length < zipMagic.length) return false;
  for (var i = 0; i < zipMagic.length; i++) {
    if (bytes[i] != zipMagic[i]) return false;
  }
  return true;
}

/// Sidecar file URL carrying the publisher's SHA256 for [version]'s archive.
String releaseChecksumUrl(String version) =>
    '${releaseAssetUrl(version)}.sha256';

/// `true` when [value] is a 64-character hex SHA256 digest.
bool isSha256Hex(String value) =>
    RegExp(r'^[0-9a-fA-F]{64}$').hasMatch(value.trim());

/// Extracts the SHA256 digest from a checksum sidecar (first 64-hex token).
/// Returns `null` when absent or malformed; never trusts surrounding text.
String? parseSha256Checksum(String text) {
  final match = RegExp(r'\b[0-9a-fA-F]{64}\b').firstMatch(text);
  return match?.group(0)?.toLowerCase();
}

/// Extracts the publisher SHA256 from a checksum sidecar body.
///
/// Accepts the common `<digest>  <filename>` format and a bare digest; returns
/// `null` when no 64-hex token is present.
String? sha256FromChecksumBody(String body) => parseSha256Checksum(body);

/// Quotes [value] as a single-quoted PowerShell literal.
String psQuote(String value) => "'${value.replaceAll("'", "''")}'";

/// PowerShell guard: rejects entries that escape [dest] before extraction.
///
/// Blocks absolute paths, drive-qualified names, `..` segments and any entry
/// whose resolved target is not under the destination (zip-slip).
const String zipSlipGuard = r'''
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  $archive = [System.IO.Compression.ZipFile]::OpenRead($zip)
  try {
    $destRoot = [IO.Path]::GetFullPath($dest).TrimEnd('\','/') + [IO.Path]::DirectorySeparatorChar
    foreach ($entry in $archive.Entries) {
      $name = $entry.FullName
      if ([string]::IsNullOrWhiteSpace($name) -or $name.StartsWith('/') -or $name.StartsWith('\') -or $name -match '^[A-Za-z]:') { throw "unsafe zip entry: $name" }
      if (($name -split '[/\\]') -contains '..') { throw "unsafe zip entry: $name" }
      $resolved = [IO.Path]::GetFullPath([IO.Path]::Combine($dest, $name))
      if (-not $resolved.StartsWith($destRoot, [StringComparison]::OrdinalIgnoreCase)) { throw "zip slip blocked: $name" }
    }
  } finally { $archive.Dispose() }
''';

/// Builds the PowerShell updater script for [pid].
///
/// It waits for the process to exit (at most 120 s), verifies the archive's
/// SHA256 when [expectedSha256] is supplied, checks every zip entry for
/// zip-slip, expands [zipPath] over [appDirectory], relaunches [exePath] and
/// removes the archive and itself.
String buildUpdaterScript({
  required int pid,
  required String zipPath,
  required String appDirectory,
  required String exePath,
  String? expectedSha256,
}) {
  final log = p.join(appDirectory, 'update.log');
  final checksum = expectedSha256 != null && isSha256Hex(expectedSha256)
      ? expectedSha256.trim().toLowerCase()
      : null;
  return <String>[
    "\$ErrorActionPreference = 'Stop'",
    '\$targetPid = $pid',
    '\$zip = ${psQuote(zipPath)}',
    '\$dest = ${psQuote(appDirectory)}',
    '\$exe = ${psQuote(exePath)}',
    '\$log = ${psQuote(log)}',
    'function Write-UpdateLog([string]\$message) {',
    '  "\$(Get-Date -Format o) \$message" |'
        ' Out-File -LiteralPath \$log -Append -Encoding utf8',
    '}',
    'try {',
    '  Write-UpdateLog "waiting for process \$targetPid to exit"',
    '  \$deadline = (Get-Date).AddSeconds(120)',
    '  while ((Get-Process -Id \$targetPid -ErrorAction SilentlyContinue) -and'
        ' ((Get-Date) -lt \$deadline)) {',
    '    Start-Sleep -Milliseconds 300',
    '  }',
    '  Start-Sleep -Milliseconds 500',
    if (checksum != null) ...[
      '  Write-UpdateLog "verifying archive SHA256"',
      '  \$actual = (Get-FileHash -LiteralPath \$zip -Algorithm SHA256).Hash'
          '.ToLowerInvariant()',
      "  if (\$actual -ne ${psQuote(checksum)}) { throw 'archive SHA256 mismatch' }",
    ],
    '  Write-UpdateLog "validating zip entries"',
    ...zipSlipGuard.trim().split('\n'),
    '  Write-UpdateLog "expanding \$zip into \$dest"',
    '  Expand-Archive -LiteralPath \$zip -DestinationPath \$dest -Force',
    '  Write-UpdateLog "relaunching \$exe"',
    '  Start-Process -FilePath \$exe -WorkingDirectory \$dest',
    '  Remove-Item -LiteralPath \$zip -Force -ErrorAction SilentlyContinue',
    '  Write-UpdateLog "update finished"',
    '} catch {',
    '  Write-UpdateLog "update failed: \$_"',
    '} finally {',
    '  Remove-Item -LiteralPath \$MyInvocation.MyCommand.Path -Force'
        ' -ErrorAction SilentlyContinue',
    '}',
    '',
  ].join('\r\n');
}
