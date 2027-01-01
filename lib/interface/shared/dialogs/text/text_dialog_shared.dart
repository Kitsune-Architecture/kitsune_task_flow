import 'package:flutter/material.dart';
import 'package:kitsune_task_flow/interface/shared/components/components_shared.dart';

/// Asks for a text: the name of a new project, the title of a task.
///
/// It is a dialog of `shared/` because two screens open it. It returns the text
/// written, or `null` if it is cancelled; **what is done with it is decided by
/// whoever opens it**.
class TextDialogShared extends StatefulWidget {
  /// Constructor.
  const TextDialogShared({
    required this.title,
    required this.label,
    required this.confirm,
    super.key,
  });

  /// Title of the dialog.
  final String title;

  /// Label of the field.
  final String label;

  /// Text of the button that confirms.
  final String confirm;

  /// Opens the dialog and waits for the text.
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

  /// `Navigator` only to close the dialog one opened oneself.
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
