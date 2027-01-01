/// Date format of the interface.
extension DateExtensionShared on DateTime {
  /// Short readable label: `YYYY-MM-DD HH:MM`.
  String get label {
    String two(int n) => n.toString().padLeft(2, '0');
    return '$year-${two(month)}-${two(day)} ${two(hour)}:${two(minute)}';
  }
}
