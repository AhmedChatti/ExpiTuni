/// Client-side "open now" check from Firestore openingHours map.
abstract final class OpeningHoursUtils {
  static bool isOpenNow(Map<String, dynamic> hours) {
    if (hours.isEmpty) return true;
    const days = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'];
    final now = DateTime.now();
    final key = days[now.weekday - 1];
    final day = hours[key] as Map<String, dynamic>?;
    if (day == null) return false;
    final open = _parseTime(day['open'] as String?);
    final close = _parseTime(day['close'] as String?);
    if (open == null || close == null) return true;
    final minutes = now.hour * 60 + now.minute;
    return minutes >= open && minutes <= close;
  }

  static int? _parseTime(String? value) {
    if (value == null || !value.contains(':')) return null;
    final parts = value.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }
}

/// Default popularity weights — tunable via Remote Config in Cloud Functions.
abstract final class TrendingWeights {
  static const double rating = 3.0;
  static const double comment = 2.0;
  static const double favorite = 2.5;
  static const double share = 1.5;
  static const double view = 0.5;
  static const double navigation = 2.0;
  static const double featuredBonus = 50.0;
}
