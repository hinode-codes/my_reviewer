// models/quiz_db_constants.dart
abstract final class QuizDbConstants {
  static const secondsPerMinute = 60;
}

// lib/src/features/learn/models/quiz_day.dart

/// Calendar-day utilities aligned with [QuizActivityDao]'s local-day SQL
/// calculation (`startedAt + utcOffsetMinutes`).
abstract final class QuizDay {
  /// Current local offset from UTC in minutes.
  static int get utcOffsetMinutes => DateTime.now().timeZoneOffset.inMinutes;

  /// Today's calendar day (`yyyy-MM-dd`) in the device's current offset.
  static String today() => fromDateTime(DateTime.now());

  /// Formats [dateTime] as `yyyy-MM-dd` using [utcOffsetMinutes] (defaults to
  /// [dateTime]'s own timezone offset).
  static String fromDateTime(DateTime dateTime, {int? utcOffsetMinutes}) {
    final offset = utcOffsetMinutes ?? dateTime.timeZoneOffset.inMinutes;
    final shifted = dateTime.toUtc().add(Duration(minutes: offset));
    final y = shifted.year.toString().padLeft(4, '0');
    final m = shifted.month.toString().padLeft(2, '0');
    final d = shifted.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Parses a `yyyy-MM-dd` day string into a local midnight [DateTime].
  static DateTime parse(String day) {
    final parts = day.split('-');
    if (parts.length != 3) {
      throw FormatException('Expected yyyy-MM-dd day string, got "$day"');
    }
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  /// Adds [days] (positive or negative) to a `yyyy-MM-dd` string without DST
  /// drift.
  static String addDays(String day, int days) {
    final parsed = parse(day);
    final shifted = DateTime.utc(parsed.year, parsed.month, parsed.day + days);
    final y = shifted.year.toString().padLeft(4, '0');
    final m = shifted.month.toString().padLeft(2, '0');
    final d = shifted.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
