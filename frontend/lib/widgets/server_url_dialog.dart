import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';

Future<String?> showServerUrlDialog({
  required BuildContext context,
  required String currentUrl,
}) async {
  final controller = TextEditingController(text: currentUrl);
  final formKey = GlobalKey<FormState>();

  final result = await showDialog<String>(
    context: context,
    builder: (ctx) {
      return AlertDialog(
        title: const Text('Konfigurasi URL Server'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Masukkan alamat base API Laravel. Untuk Emulator Android gunakan default, untuk HP fisik gunakan IP Wi-Fi laptop.',
                style: Theme.of(ctx).textTheme.bodySmall?.copyWith(height: 1.5),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: controller,
                keyboardType: TextInputType.url,
                autocorrect: false,
                validator: AppValidators.serverUrl,
                decoration: const InputDecoration(
                  labelText: 'Base URL API',
                  hintText: 'http://192.168.1.10:8000/api',
                ),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () {
                    controller.text = AppConstants.defaultBaseUrl;
                  },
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
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.of(ctx).pop(controller.text.trim());
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              minimumSize: const Size(0, 44),
            ),
            child: const Text('Simpan'),
          ),
        ],
      );
    },
  );

  controller.dispose();
  return result;
}
