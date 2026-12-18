import 'package:intl/intl.dart';

final DateFormat _detailsDateFormat = DateFormat('MMM d, y hh:mm a');

/// Formats a document creation timestamp like `Dec 16, 2025 09:20 AM`.
String formatDetailsDateTime(DateTime dateTime) =>
    _detailsDateFormat.format(dateTime.toLocal());

/// Formats a file size in bytes into a compact human-readable label.
String formatDetailsFileSize(int bytes) {
  if (bytes < 1024) {
    return '$bytes B';
  }
  const kb = 1024;
  const mb = kb * 1024;
  const gb = mb * 1024;

  if (bytes < mb) {
    return '${(bytes / kb).toStringAsFixed(1)} KB';
  }
  if (bytes < gb) {
    return '${(bytes / mb).toStringAsFixed(1)} MB';
  }
  return '${(bytes / gb).toStringAsFixed(2)} GB';
}

/// Formats a duration in milliseconds into compact units (`42s`, `1m 12s`).
String formatDetailsDuration(int ms) {
  if (ms <= 0) {
    return '0s';
  }

  var totalSeconds = (ms / 1000).round();
  if (totalSeconds == 0) {
    totalSeconds = 1;
  }

  if (totalSeconds < 60) {
    return '${totalSeconds}s';
  }

  final hours = totalSeconds ~/ 3600;
  final minutes = (totalSeconds % 3600) ~/ 60;
  final seconds = totalSeconds % 60;

  if (hours > 0) {
    return minutes > 0 ? '${hours}h ${minutes}m' : '${hours}h';
  }
  return seconds > 0 ? '${minutes}m ${seconds}s' : '${minutes}m';
}
