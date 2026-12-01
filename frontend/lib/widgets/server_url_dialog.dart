import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';

Future<String?> showServerUrlDialog({
  required BuildContext context,
  required String currentUrl,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  return showDialog<String>(
    context: context,
    builder: (_) => ServerUrlDialog(currentUrl: currentUrl),
  );
}

class ServerUrlDialog extends StatefulWidget {
  const ServerUrlDialog({
    super.key,
    required this.currentUrl,
  });

  final String currentUrl;

  @override
  State<ServerUrlDialog> createState() => _ServerUrlDialogState();
}

class _ServerUrlDialogState extends State<ServerUrlDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;
  bool _isClosing = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentUrl);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _useDefaultUrl() {
    if (_isClosing) return;
    _controller
      ..text = AppConstants.defaultBaseUrl
      ..selection = TextSelection.collapsed(
        offset: AppConstants.defaultBaseUrl.length,
      );
  }

  void _handleCancel() {
    if (_isClosing) return;
    _isClosing = true;
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop();
  }

  void _handleSubmit() {
    if (_isClosing) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    _isClosing = true;
    final trimmedUrl = _controller.text.trim();
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop(trimmedUrl);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Konfigurasi URL Server'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Masukkan alamat base API Laravel. Untuk Emulator Android gunakan default, untuk HP fisik gunakan IP Wi-Fi laptop.',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(height: 1.5),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _controller,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.done,
                autocorrect: false,
                validator: AppValidators.serverUrl,
                onFieldSubmitted: (_) => _handleSubmit(),
                decoration: const InputDecoration(
                  labelText: 'Base URL API',
                  hintText: 'http://192.168.1.10:8000/api',
                ),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _useDefaultUrl,
                  icon: const Icon(Icons.restore, size: 16),
                  label: const Text('Gunakan Default Emulator'),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      actions: [
        OutlinedButton(
          onPressed: _handleCancel,
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _handleSubmit,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            minimumSize: const Size(0, 44),
          ),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
