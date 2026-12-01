import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';

Future<bool> showConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  String confirmLabel = 'Konfirmasi',
  String cancelLabel = 'Batal',
  bool isDestructive = false,
}) async {
  FocusManager.instance.primaryFocus?.unfocus();
  final result = await showDialog<bool>(
    context: context,
    builder: (_) => _ConfirmDialog(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      isDestructive: isDestructive,
    ),
  );
  return result ?? false;
}

Future<void> showInfoDialog({
  required BuildContext context,
  required String title,
  required String message,
  String buttonLabel = 'Mengerti',
}) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await showDialog<void>(
    context: context,
    builder: (_) => _InfoDialog(
      title: title,
      message: message,
      buttonLabel: buttonLabel,
    ),
  );
}

class _ConfirmDialog extends StatefulWidget {
  const _ConfirmDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.isDestructive,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final bool isDestructive;

  @override
  State<_ConfirmDialog> createState() => _ConfirmDialogState();
}

class _ConfirmDialogState extends State<_ConfirmDialog> {
  bool _isClosing = false;

  void _close(bool confirmed) {
    if (_isClosing) return;
    _isClosing = true;
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop(confirmed);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Text(widget.message),
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      actions: [
        OutlinedButton(
          onPressed: () => _close(false),
          child: Text(widget.cancelLabel),
        ),
        ElevatedButton(
          onPressed: () => _close(true),
          style: widget.isDestructive
              ? ElevatedButton.styleFrom(
                  backgroundColor: AppColors.danger,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 44),
                )
              : ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                ),
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}

class _InfoDialog extends StatefulWidget {
  const _InfoDialog({
    required this.title,
    required this.message,
    required this.buttonLabel,
  });

  final String title;
  final String message;
  final String buttonLabel;

  @override
  State<_InfoDialog> createState() => _InfoDialogState();
}

class _InfoDialogState extends State<_InfoDialog> {
  bool _isClosing = false;

  void _close() {
    if (_isClosing) return;
    _isClosing = true;
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Text(widget.message),
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      actions: [
        ElevatedButton(
          onPressed: _close,
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(0, 42),
          ),
          child: Text(widget.buttonLabel),
        ),
      ],
    );
  }
}
