class RankUtils {
  static const List<(int, String)> _thresholds = [
    (0, 'Novice'),
    (50, 'Observateur'),
    (150, 'Naturaliste'),
    (300, 'Expert'),
    (500, 'Ornithologue'),
  ];

  static String getRankName(int pts) {
    String rank = _thresholds.first.$2;
    for (final (threshold, name) in _thresholds) {
      if (pts >= threshold) rank = name;
    }
    return rank;
  }

  static int getPrevThreshold(int pts) {
    int prev = 0;
    for (final (threshold, _) in _thresholds) {
      if (pts >= threshold) prev = threshold;
    }
    return prev;
  }

  static int? getNextThreshold(int pts) {
    for (final (threshold, _) in _thresholds) {
      if (pts < threshold) return threshold;
    }
    return null;
  }

  static String? getNextRankName(int pts) {
    for (final (threshold, name) in _thresholds) {
      if (pts < threshold) return name;
    }
    return null;
  }

  /// Returns the new rank name if the user leveled up, null otherwise.
  static String? checkRankUp(int ptsBefore, int ptsAfter) {
    final before = getRankName(ptsBefore);
    final after = getRankName(ptsAfter);
    return before != after ? after : null;
  }
}
