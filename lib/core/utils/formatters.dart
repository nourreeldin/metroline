/// Formatting utilities for distance, duration, and currency display.
class Formatters {
  /// Formats meters into a human-readable distance string.
  static String distance(int meters) {
    if (meters < 1000) return '$meters m';
    final km = (meters / 1000).toStringAsFixed(1);
    return '$km km';
  }

  /// Formats seconds into a human-readable duration.
  static String duration(int seconds) {
    final mins = (seconds / 60).ceil();
    if (mins < 60) return '$mins min';
    final hours = mins ~/ 60;
    final remaining = mins % 60;
    return remaining > 0 ? '${hours}h ${remaining}m' : '${hours}h';
  }

  /// Formats a price in Egyptian Pounds.
  static String fareEgp(double amount) {
    if (amount == amount.roundToDouble()) {
      return '${amount.round()} EGP';
    }
    return '${amount.toStringAsFixed(1)} EGP';
  }

  /// Returns a time-based greeting key for localization.
  static String greetingKey() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'greeting_morning';
    if (hour < 17) return 'greeting_afternoon';
    return 'greeting_evening';
  }

  /// Formats walking time estimate from distance in meters (avg 5km/h).
  static int walkingMinutes(int meters) => (meters / 83.3).ceil(); // ~83m/min
}
