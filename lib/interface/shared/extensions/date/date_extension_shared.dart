/// Formato de fecha de la interfaz.
extension DateExtensionShared on DateTime {
  /// Etiqueta corta legible: `AAAA-MM-DD HH:MM`.
  String get label {
    String two(int n) => n.toString().padLeft(2, '0');
    return '$year-${two(month)}-${two(day)} ${two(hour)}:${two(minute)}';
  }
}
