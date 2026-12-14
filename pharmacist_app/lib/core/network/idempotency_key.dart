import 'dart:math';

/// Generates the value of the `Idempotency-Key` header.
///
/// A version 4 UUID from [Random.secure]. The key only has to be unique, not
/// unguessable, but a key an attacker can predict lets them collide with
/// someone else's request, so the secure generator is the right default and
/// costs nothing at the rate the app creates them.
abstract final class IdempotencyKey {
  static final Random _random = Random.secure();

  /// A new key, in the canonical hyphenated form.
  static String generate() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));

    // Version 4 and the RFC 4122 variant, as the specification requires.
    bytes[6] = (bytes[6] & 0x0F) | 0x40;
    bytes[8] = (bytes[8] & 0x3F) | 0x80;

    final hex = bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();

    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
        '${hex.substring(20)}';
  }
}
