import 'package:flutter/material.dart';
import 'package:kitsune_task_flow/interface/shared/components/components_shared.dart';

/// Pide un texto: el nombre de un proyecto nuevo, el título de una tarea.
///
/// Es un diálogo de `shared/` porque lo abren dos pantallas. Devuelve el texto
/// escrito, o `null` si se cancela; **qué se hace con él lo decide quien lo
/// abre**.
class TextDialogShared extends StatefulWidget {
  /// Constructor.
  const TextDialogShared({
    required this.title,
    required this.label,
    required this.confirm,
    super.key,
  });

  /// Título del diálogo.
  final String title;

  /// Etiqueta del campo.
  final String label;

  /// Texto del botón que confirma.
  final String confirm;

  /// Abre el diálogo y espera el texto.
  static Future<String?> open(
    BuildContext context, {
    required String title,
    required String label,
    required String confirm,
  }) => showDialog<String>(
    context: context,
    builder: (_) =>
        TextDialogShared(title: title, label: label, confirm: confirm),
  );

  @override
  State<TextDialogShared> createState() => _TextDialogSharedState();
}

class _TextDialogSharedState extends State<TextDialogShared> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// `Navigator` solo para cerrar el diálogo que uno abrió.
  void _close([String? text]) => Navigator.of(context).pop(text);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(labelText: widget.label),
        onSubmitted: _close,
      ),
      actions: [
        ButtonComponentShared(
          label: 'Cancelar',
          onPressed: _close,
          theme: const ThemeButtonShared.quiet(),
        ),
        ButtonComponentShared(
          label: widget.confirm,
          onPressed: () => _close(_controller.text),
        ),
      ],
    );
  }
}
