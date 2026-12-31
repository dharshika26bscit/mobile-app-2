import 'dart:math';

/// Generates readable, collision-free unique group IDs like `GRP-4K9X2M`.
abstract final class GroupIdGenerator {
  static const String _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  static final Random _random = Random();

  static String generate({
    Set<String> existingIds = const {},
    Random? random,
  }) {
    final rng = random ?? _random;
    for (var attempt = 0; attempt < 50; attempt++) {
      final buffer = StringBuffer('GRP-');
      for (var i = 0; i < 6; i++) {
        buffer.write(_alphabet[rng.nextInt(_alphabet.length)]);
      }
      final candidate = buffer.toString();
      if (!existingIds.contains(candidate)) {
        return candidate;
      }
    }
    final fallback = DateTime.now()
        .microsecondsSinceEpoch
        .toRadixString(36)
        .toUpperCase();
    return 'GRP-${fallback.substring(fallback.length > 6 ? fallback.length - 6 : 0)}';
  }
}
