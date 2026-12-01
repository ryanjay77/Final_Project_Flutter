/// General string and date formatting helpers.
class Formatters {
  /// Converts minutes into human-friendly duration string (e.g. "25 mins" or "1 hr 15 mins")
  static String formatDuration(int minutes) {
    if (minutes <= 0) return '0 min';
    if (minutes < 60) return '$minutes min${minutes > 1 ? 's' : ''}';

    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;

    if (remainingMinutes == 0) {
      return '$hours hr${hours > 1 ? 's' : ''}';
    }
    return '$hours hr${hours > 1 ? 's' : ''} $remainingMinutes min${remainingMinutes > 1 ? 's' : ''}';
  }

  /// Formats servings count
  static String formatServings(int servings) {
    return '$servings ${servings == 1 ? 'serving' : 'servings'}';
  }
}

