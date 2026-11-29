/// Download integrity helpers: publisher checksum sidecar + archive hashing.
///
/// BUG-5 hardening: an update archive must be verified against the publisher's
/// SHA256 before a helper script expands it over the application directory.
library;

import 'dart:io';

import 'package:crypto/crypto.dart';

import 'http_client.dart';
import 'updater_script.dart'
    show parseSha256Checksum, releaseChecksumUrl, isSha256Hex;
import 'version_util.dart' show isValidVersion;

/// Fetches the publisher's checksum sidecar for [version].
///
/// Returns `null` when the asset is missing/unparseable so callers can fall
/// back to the zip magic check; the sidecar is intentionally tiny (≤512 B).
typedef ReleaseChecksumFetcher = Future<String?> Function(String version);

/// Largest checksum sidecar accepted; a real sidecar is well under 1 KiB.
const int maxChecksumBytes = 512;

/// Fetches and parses the publisher's `.sha256` sidecar for [version].
///
/// Returns `null` for missing/oversized/malformed sidecars (legacy releases
/// predate the sidecar), so callers can fall back to the zip magic check.
Future<String?> fetchReleaseChecksum(
  String version, {
  Duration timeout = const Duration(seconds: 15),
}) async {
  if (!isValidVersion(version)) return null;
  final uri = Uri.parse(releaseChecksumUrl(version));
  final client = sharedHttpClient(connectionTimeout: timeout);
  final request = await client.getUrl(uri).timeout(timeout);
  request.headers.set(HttpHeaders.userAgentHeader, 'SyncthingIgnoreGUI');
  final response = await request.close().timeout(timeout);
  if (response.statusCode != HttpStatus.ok) return null;
  final bytes = <int>[];
  await for (final chunk in response.timeout(timeout)) {
    bytes.addAll(chunk);
    if (bytes.length > maxChecksumBytes) return null;
  }
  return parseSha256Checksum(String.fromCharCodes(bytes));
}

/// Computes the lowercase SHA256 of [file] without loading it all into memory.
Future<String> sha256OfFile(File file) async {
  final digestSink = _DigestSink();
  final hashSink = sha256.startChunkedConversion(digestSink);
  await for (final chunk in file.openRead()) {
    hashSink.add(chunk);
  }
  hashSink.close();
  return digestSink.digest;
}

/// Validates a publisher digest and compares it with [archive].
///
/// Returns the normalized digest for the updater script, throws when the
/// digest is malformed or the archive bytes do not match. The archive is
/// deleted on mismatch so a bad download is never relaunched.
Future<String> verifyArchive(
  File archive,
  String publisherDigest,
) async {
  if (!isSha256Hex(publisherDigest)) {
    throw const HttpException('invalid publisher SHA256 checksum');
  }
  final expected = publisherDigest.trim().toLowerCase();
  if (await sha256OfFile(archive) == expected) return expected;
  try {
    await archive.delete();
  } on Exception {
    // best effort
  }
  throw const HttpException('archive SHA256 mismatch');
}

/// Minimal [Sink] that collects the final hex digest from `crypto`.
class _DigestSink implements Sink<Digest> {
  String digest = '';

  @override
  void add(Digest data) => digest = data.toString();

  @override
  void close() {}
}
