/// Extensiones de formato de fecha para la interfaz.
extension DateLabelExtension on DateTime {
  /// Etiqueta corta legible: `AAAA-MM-DD HH:MM`.
  String get label {
    String two(int n) => n.toString().padLeft(2, '0');
    return '$year-${two(month)}-${two(day)} ${two(hour)}:${two(minute)}';
  }
}
