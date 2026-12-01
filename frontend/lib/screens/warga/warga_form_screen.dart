import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/kartu_keluarga_model.dart';
import '../../models/warga_model.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/kartu_keluarga_provider.dart';
import '../../providers/warga_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/kartu_keluarga_picker_modal.dart';
import '../../widgets/kartu_keluarga_preview_card.dart';
import '../../widgets/state_views.dart';
import '../../widgets/warga_avatar.dart';
import '../kartu_keluarga/kartu_keluarga_form_screen.dart';

class WargaCreateScreen extends StatelessWidget {
  const WargaCreateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _WargaFormScaffold(
      title: 'Tambah Warga',
      submitLabel: 'Simpan Data Warga',
    );
  }
}

class WargaEditScreen extends StatelessWidget {
  const WargaEditScreen({
    super.key,
    required this.warga,
  });

  final WargaModel warga;

  @override
  Widget build(BuildContext context) {
    return _WargaFormScaffold(
      title: 'Edit Data Warga',
      submitLabel: 'Simpan Perubahan',
      initialData: warga,
    );
  }
}

class _WargaFormScaffold extends StatefulWidget {
  const _WargaFormScaffold({
    required this.title,
    required this.submitLabel,
    this.initialData,
  });

  final String title;
  final String submitLabel;
  final WargaModel? initialData;

  @override
  State<_WargaFormScaffold> createState() => _WargaFormScaffoldState();
}

class _WargaFormScaffoldState extends State<_WargaFormScaffold> {
  static const List<String> _hubunganOptions = [
    'Kepala Keluarga',
    'Istri',
    'Anak',
    'Lainnya',
  ];

  static const List<String> _jenisKelaminOptions = [
    'Laki-laki',
    'Perempuan',
  ];

  static const List<String> _agamaOptions = [
    'Islam',
    'Kristen',
    'Katolik',
    'Hindu',
    'Buddha',
    'Konghucu',
    'Lainnya',
  ];

  static const List<String> _statusPerkawinanOptions = [
    'Belum Kawin',
    'Kawin',
    'Cerai Hidup',
    'Cerai Mati',
  ];

  static const List<String> _pendidikanOptions = [
    'Tidak/Belum Sekolah',
    'SD',
    'SMP',
    'SMA',
    'D3',
    'S1',
    'S2',
    'S3',
    'Lainnya',
  ];

  static const List<String> _statusWargaOptions = [
    'Aktif',
    'Pindah',
    'Meninggal',
  ];

  final _formKey = GlobalKey<FormState>();
  final _imagePicker = ImagePicker();

  late final TextEditingController _nikController;
  late final TextEditingController _namaController;
  late final TextEditingController _tempatLahirController;
  late final TextEditingController _tanggalLahirDisplayController;
  late final TextEditingController _pekerjaanController;
  late final TextEditingController _noTeleponController;
  late final TextEditingController _tanggalMasukDisplayController;

  List<KartuKeluargaModel> _kkOptions = [];
  bool _isLoadingKk = true;
  String? _kkLoadError;

  KartuKeluargaModel? _selectedKk;
  String? _kkValidationError;

  String? _hubunganKeluarga;
  String? _jenisKelamin;
  String? _agama;
  String? _statusPerkawinan;
  String? _pendidikan;
  String _statusWarga = 'Aktif';

  DateTime? _tanggalLahir;
  DateTime? _tanggalMasuk;
  String? _pickedPhotoPath;

  Map<String, List<String>> _serverFieldErrors = {};
  String? _formErrorBanner;

  bool get _isEdit => widget.initialData != null;

  @override
  void initState() {
    super.initState();
    final warga = widget.initialData;

    _nikController = TextEditingController(text: warga?.nik ?? '');
    _namaController = TextEditingController(text: warga?.namaLengkap ?? '');
    _tempatLahirController =
        TextEditingController(text: warga?.tempatLahir ?? '');
    _pekerjaanController = TextEditingController(text: warga?.pekerjaan ?? '');
    _noTeleponController =
        TextEditingController(text: warga?.noTelepon ?? '');

    _hubunganKeluarga = warga?.hubunganKeluarga;
    _jenisKelamin = warga?.jenisKelamin;
    _agama = warga?.agama;
    _statusPerkawinan = warga?.statusPerkawinan;
    _pendidikan = warga?.pendidikan;
    _statusWarga = warga?.statusWarga ?? 'Aktif';

    _tanggalLahir =
        warga != null ? DateTime.tryParse(warga.tanggalLahir) : null;
    _tanggalMasuk = warga != null
        ? DateTime.tryParse(warga.tanggalMasuk)
        : DateTime.now();

    _tanggalLahirDisplayController = TextEditingController(
      text: _tanggalLahir != null
          ? AppFormatters.formatDate(
              AppFormatters.formatIsoDate(_tanggalLahir!),
            )
          : '',
    );
    _tanggalMasukDisplayController = TextEditingController(
      text: _tanggalMasuk != null
          ? AppFormatters.formatDate(
              AppFormatters.formatIsoDate(_tanggalMasuk!),
            )
          : '',
    );

    _selectedKk = warga?.kartuKeluarga;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadKartuKeluargaOptions();
    });
  }

  @override
  void dispose() {
    _nikController.dispose();
    _namaController.dispose();
    _tempatLahirController.dispose();
    _tanggalLahirDisplayController.dispose();
    _pekerjaanController.dispose();
    _noTeleponController.dispose();
    _tanggalMasukDisplayController.dispose();
    super.dispose();
  }

  Future<void> _loadKartuKeluargaOptions() async {
    setState(() {
      _isLoadingKk = true;
      _kkLoadError = null;
    });

    try {
      final list =
          await context.read<KartuKeluargaProvider>().fetchAllOptions();
      if (!mounted) return;

      KartuKeluargaModel? matchedKk = _selectedKk;
      final targetKkId = _selectedKk?.id ?? widget.initialData?.kartuKeluargaId;
      if (targetKkId != null) {
        for (final kk in list) {
          if (kk.id == targetKkId) {
            matchedKk = kk;
            break;
          }
        }
      }

      setState(() {
        _kkOptions = list;
        _selectedKk = matchedKk;
        _isLoadingKk = false;
        _kkLoadError = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingKk = false;
        _kkLoadError = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingKk = false;
        _kkLoadError = 'Gagal memuat daftar Kartu Keluarga terdaftar.';
      });
    }
  }

  Future<void> _openCreateKartuKeluargaShortcut() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => const KartuKeluargaCreateScreen(),
      ),
    );
    if (created == true && mounted) {
      await _loadKartuKeluargaOptions();
    }
  }

  Future<void> _openKartuKeluargaPicker() async {
    final result = await showKartuKeluargaPickerModal(
      context: context,
      options: _kkOptions,
      selectedId: _selectedKk?.id,
      title: 'Pilih Kartu Keluarga',
      allowClear: false,
    );

    if (result != null && result.selected != null && mounted) {
      setState(() {
        _selectedKk = result.selected;
        _kkValidationError = null;
      });
      _clearFieldError('kartu_keluarga_id');
    }
  }

  Future<void> _pickDate({required bool isBirthDate}) async {
    final now = DateTime.now();
    final initial = isBirthDate
        ? (_tanggalLahir ?? DateTime(now.year - 25, now.month, now.day))
        : (_tanggalMasuk ?? now);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(now) ? now : initial,
      firstDate: DateTime(1900),
      lastDate: now,
      helpText: isBirthDate ? 'Pilih Tanggal Lahir' : 'Pilih Tanggal Masuk',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );

    if (picked == null || !mounted) return;

    final formatted = AppFormatters.formatDate(
      AppFormatters.formatIsoDate(picked),
    );

    setState(() {
      if (isBirthDate) {
        _tanggalLahir = picked;
        _tanggalLahirDisplayController.text = formatted;
      } else {
        _tanggalMasuk = picked;
        _tanggalMasukDisplayController.text = formatted;
      }
    });
    _clearFieldError(isBirthDate ? 'tanggal_lahir' : 'tanggal_masuk');
  }

  Future<void> _pickProfilePhoto(ImageSource source) async {
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1200,
        imageQuality: 85,
      );
      if (picked == null || !mounted) return;

      setState(() {
        _pickedPhotoPath = picked.path;
      });
      _clearFieldError('foto_profil');
    } on PlatformException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.message?.isNotEmpty == true
                ? 'Gagal mengakses gambar: ${e.message}'
                : 'Gagal membuka ${source == ImageSource.camera ? "kamera" : "galeri"}. Periksa izin perangkat.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal memilih foto profil. Coba lagi.'),
        ),
      );
    }
  }

  String? _fieldError(String key) {
    final list = _serverFieldErrors[key];
    if (list == null || list.isEmpty) return null;
    return list.first;
  }

  void _clearFieldError(String key) {
    if (_serverFieldErrors.containsKey(key) || _formErrorBanner != null) {
      setState(() {
        final next = Map<String, List<String>>.from(_serverFieldErrors);
        next.remove(key);
        _serverFieldErrors = next;
        _formErrorBanner = null;
      });
    }
  }

  List<String> _optionsWithCurrent(List<String> base, String? current) {
    if (current == null || current.trim().isEmpty) return base;
    if (base.contains(current)) return base;
    return [current, ...base];
  }

  Future<void> _handleSubmit() async {
    final wargaProvider = context.read<WargaProvider>();
    if (wargaProvider.isSubmitting) return;

    FocusManager.instance.primaryFocus?.unfocus();

    setState(() {
      _serverFieldErrors = {};
      _formErrorBanner = null;
      _kkValidationError = _selectedKk == null
          ? 'Kartu Keluarga wajib dipilih dari daftar KK terdaftar.'
          : null;
    });

    final formValid = _formKey.currentState?.validate() ?? false;
    if (!formValid || _selectedKk == null) {
      if (_selectedKk == null) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(
            content: Text('Pilih Kartu Keluarga terlebih dahulu.'),
          ),
        );
      }
      return;
    }

    if (_tanggalLahir == null || _tanggalMasuk == null) {
      return;
    }

    final payload = WargaPayload(
      kartuKeluargaId: _selectedKk!.id,
      nik: _nikController.text,
      namaLengkap: _namaController.text,
      hubunganKeluarga: _hubunganKeluarga!,
      jenisKelamin: _jenisKelamin!,
      tempatLahir: _tempatLahirController.text,
      tanggalLahir: AppFormatters.formatIsoDate(_tanggalLahir!),
      agama: _agama!,
      statusPerkawinan: _statusPerkawinan!,
      pendidikan: _pendidikan!,
      pekerjaan: _pekerjaanController.text,
      noTelepon: _noTeleponController.text,
      statusWarga: _statusWarga,
      tanggalMasuk: AppFormatters.formatIsoDate(_tanggalMasuk!),
      fotoProfilPath: _pickedPhotoPath,
    );

    final dashboardProvider = context.read<DashboardProvider>();
    final kkProvider = context.read<KartuKeluargaProvider>();

    final result = _isEdit
        ? await wargaProvider.update(widget.initialData!.id, payload)
        : await wargaProvider.create(payload);

    if (!mounted) return;

    if (result.success) {
      // Refresh modul terkait secara non-blocking agar kegagalan sekunder tidak membatalkan status sukses.
      dashboardProvider.fetchSummary(silent: true);
      kkProvider.fetchList(refresh: true);
      kkProvider.refreshSelectedDetailIfLoaded();

      ScaffoldMessenger.maybeOf(context)
        ?..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(
              result.message ??
                  (_isEdit
                      ? 'Data warga berhasil diperbarui.'
                      : 'Data warga berhasil ditambahkan.'),
            ),
          ),
        );
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _serverFieldErrors = result.fieldErrors;
        _formErrorBanner = result.message;
        _kkValidationError = _fieldError('kartu_keluarga_id');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting =
        context.select<WargaProvider, bool>((p) => p.isSubmitting);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
      ),
      body: SafeArea(
        top: false,
        child: _buildBody(isSubmitting),
      ),
    );
  }

  Widget _buildBody(bool isSubmitting) {
    if (_isLoadingKk) {
      return const AppLoadingView(
        message: 'Memuat daftar Kartu Keluarga terdaftar...',
      );
    }

    if (_kkLoadError != null) {
      return AppErrorView(
        message: _kkLoadError!,
        onRetry: _loadKartuKeluargaOptions,
      );
    }

    if (_kkOptions.isEmpty) {
      return _buildNoKartuKeluargaBlockedView();
    }

    final theme = Theme.of(context);
    final kkErrorText = _kkValidationError ?? _fieldError('kartu_keluarga_id');
    final photoErrorText = _fieldError('foto_profil');

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          if (_formErrorBanner != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.dangerSoft,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.danger.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 18,
                    color: AppColors.danger,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _formErrorBanner!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.danger,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Section 1: Pilihan Kartu Keluarga (Wajib dari daftar KK terdaftar)
          AppCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kartu Keluarga Terkait *',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Nomor KK wajib dipilih dari daftar Kartu Keluarga yang sudah terdaftar.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: isSubmitting ? null : _openKartuKeluargaPicker,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: kkErrorText != null
                            ? AppColors.danger
                            : AppColors.border,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.home_work_outlined,
                          size: 18,
                          color: _selectedKk != null
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _selectedKk != null
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _selectedKk!.nomorKk,
                                      style: AppTheme.tabularStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _selectedKk!.namaKepalaKeluarga,
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                )
                              : Text(
                                  'Pilih Nomor Kartu Keluarga...',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: AppColors.textTertiary,
                                  ),
                                ),
                        ),
                        const Icon(
                          Icons.keyboard_arrow_down,
                          size: 20,
                          color: AppColors.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
                if (kkErrorText != null) ...[
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: Text(
                      kkErrorText,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.danger,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
                if (_selectedKk != null) ...[
                  const SizedBox(height: 12),
                  KartuKeluargaPreviewCard(
                    kartuKeluarga: _selectedKk!,
                    sectionLabel: 'PREVIEW INFO KARTU KELUARGA',
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Section 2: Foto Profil (Opsional)
          AppCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Foto Profil (Opsional)',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Format JPG, PNG, atau WEBP maksimal 2 MB.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    WargaAvatar(
                      name: _namaController.text.isNotEmpty
                          ? _namaController.text
                          : (widget.initialData?.namaLengkap ?? ''),
                      imageUrl: widget.initialData?.fotoProfilUrl,
                      localFilePath: _pickedPhotoPath,
                      size: 68,
                      borderRadius: 12,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              OutlinedButton.icon(
                                onPressed: isSubmitting
                                    ? null
                                    : () => _pickProfilePhoto(
                                          ImageSource.gallery,
                                        ),
                                icon: const Icon(
                                  Icons.photo_library_outlined,
                                  size: 16,
                                ),
                                label: const Text('Galeri'),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 38),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                ),
                              ),
                              OutlinedButton.icon(
                                onPressed: isSubmitting
                                    ? null
                                    : () => _pickProfilePhoto(
                                          ImageSource.camera,
                                        ),
                                icon: const Icon(
                                  Icons.camera_alt_outlined,
                                  size: 16,
                                ),
                                label: const Text('Kamera'),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 38),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (_pickedPhotoPath != null) ...[
                            const SizedBox(height: 6),
                            TextButton.icon(
                              onPressed: isSubmitting
                                  ? null
                                  : () => setState(() {
                                        _pickedPhotoPath = null;
                                      }),
                              icon: const Icon(Icons.close, size: 15),
                              label: const Text('Batalkan foto baru'),
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.danger,
                                padding: EdgeInsets.zero,
                                minimumSize: const Size(0, 28),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                if (photoErrorText != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    photoErrorText,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.danger,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Section 3: Identitas Pribadi
          AppCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Identitas Pribadi',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'NIK wajib terdiri dari tepat 16 digit angka (gunakan data dummy).',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nikController,
                  enabled: !isSubmitting,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  style: AppTheme.tabularStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(16),
                  ],
                  validator: (value) =>
                      AppValidators.exact16Digits(value, 'NIK'),
                  onChanged: (_) => _clearFieldError('nik'),
                  decoration: InputDecoration(
                    labelText: 'NIK *',
                    hintText: 'Contoh: 3175000000000116',
                    errorText: _fieldError('nik'),
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _namaController,
                  enabled: !isSubmitting,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  maxLength: 150,
                  validator: (value) =>
                      AppValidators.requiredField(value, 'Nama lengkap') ??
                      AppValidators.maxLength(value, 150, 'Nama lengkap'),
                  onChanged: (_) => _clearFieldError('nama_lengkap'),
                  decoration: InputDecoration(
                    labelText: 'Nama Lengkap *',
                    hintText: 'Masukkan nama lengkap warga',
                    errorText: _fieldError('nama_lengkap'),
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _hubunganKeluarga,
                  isExpanded: true,
                  items: _optionsWithCurrent(
                    _hubunganOptions,
                    _hubunganKeluarga,
                  )
                      .map(
                        (opt) => DropdownMenuItem<String>(
                          value: opt,
                          child: Text(opt),
                        ),
                      )
                      .toList(),
                  onChanged: isSubmitting
                      ? null
                      : (val) {
                          setState(() => _hubunganKeluarga = val);
                          _clearFieldError('hubungan_keluarga');
                        },
                  validator: (value) => AppValidators.requiredField(
                    value,
                    'Hubungan dalam keluarga',
                  ),
                  decoration: InputDecoration(
                    labelText: 'Hubungan dalam Keluarga *',
                    errorText: _fieldError('hubungan_keluarga'),
                  ),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _jenisKelamin,
                  isExpanded: true,
                  items: _jenisKelaminOptions
                      .map(
                        (opt) => DropdownMenuItem<String>(
                          value: opt,
                          child: Text(opt),
                        ),
                      )
                      .toList(),
                  onChanged: isSubmitting
                      ? null
                      : (val) {
                          setState(() => _jenisKelamin = val);
                          _clearFieldError('jenis_kelamin');
                        },
                  validator: (value) =>
                      AppValidators.requiredField(value, 'Jenis kelamin'),
                  decoration: InputDecoration(
                    labelText: 'Jenis Kelamin *',
                    errorText: _fieldError('jenis_kelamin'),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _tempatLahirController,
                  enabled: !isSubmitting,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  maxLength: 100,
                  validator: (value) =>
                      AppValidators.requiredField(value, 'Tempat lahir') ??
                      AppValidators.maxLength(value, 100, 'Tempat lahir'),
                  onChanged: (_) => _clearFieldError('tempat_lahir'),
                  decoration: InputDecoration(
                    labelText: 'Tempat Lahir *',
                    hintText: 'Contoh: Jakarta',
                    errorText: _fieldError('tempat_lahir'),
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _tanggalLahirDisplayController,
                  readOnly: true,
                  enabled: !isSubmitting,
                  onTap: isSubmitting ? null : () => _pickDate(isBirthDate: true),
                  style: AppTheme.tabularStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  validator: (_) => _tanggalLahir == null
                      ? 'Tanggal lahir wajib dipilih.'
                      : null,
                  decoration: InputDecoration(
                    labelText: 'Tanggal Lahir *',
                    hintText: 'Pilih tanggal lahir',
                    suffixIcon: const Icon(
                      Icons.calendar_today_outlined,
                      size: 18,
                    ),
                    errorText: _fieldError('tanggal_lahir'),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Section 4: Data Sosial & Administrasi
          AppCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Data Sosial & Administrasi',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Informasi kependudukan dan status domisili warga.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _agama,
                  isExpanded: true,
                  items: _optionsWithCurrent(_agamaOptions, _agama)
                      .map(
                        (opt) => DropdownMenuItem<String>(
                          value: opt,
                          child: Text(opt),
                        ),
                      )
                      .toList(),
                  onChanged: isSubmitting
                      ? null
                      : (val) {
                          setState(() => _agama = val);
                          _clearFieldError('agama');
                        },
                  validator: (value) =>
                      AppValidators.requiredField(value, 'Agama'),
                  decoration: InputDecoration(
                    labelText: 'Agama *',
                    errorText: _fieldError('agama'),
                  ),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _statusPerkawinan,
                  isExpanded: true,
                  items: _optionsWithCurrent(
                    _statusPerkawinanOptions,
                    _statusPerkawinan,
                  )
                      .map(
                        (opt) => DropdownMenuItem<String>(
                          value: opt,
                          child: Text(opt),
                        ),
                      )
                      .toList(),
                  onChanged: isSubmitting
                      ? null
                      : (val) {
                          setState(() => _statusPerkawinan = val);
                          _clearFieldError('status_perkawinan');
                        },
                  validator: (value) => AppValidators.requiredField(
                    value,
                    'Status perkawinan',
                  ),
                  decoration: InputDecoration(
                    labelText: 'Status Perkawinan *',
                    errorText: _fieldError('status_perkawinan'),
                  ),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _pendidikan,
                  isExpanded: true,
                  items: _optionsWithCurrent(_pendidikanOptions, _pendidikan)
                      .map(
                        (opt) => DropdownMenuItem<String>(
                          value: opt,
                          child: Text(opt),
                        ),
                      )
                      .toList(),
                  onChanged: isSubmitting
                      ? null
                      : (val) {
                          setState(() => _pendidikan = val);
                          _clearFieldError('pendidikan');
                        },
                  validator: (value) =>
                      AppValidators.requiredField(value, 'Pendidikan'),
                  decoration: InputDecoration(
                    labelText: 'Pendidikan *',
                    errorText: _fieldError('pendidikan'),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _pekerjaanController,
                  enabled: !isSubmitting,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  maxLength: 100,
                  validator: (value) =>
                      AppValidators.requiredField(value, 'Pekerjaan') ??
                      AppValidators.maxLength(value, 100, 'Pekerjaan'),
                  onChanged: (_) => _clearFieldError('pekerjaan'),
                  decoration: InputDecoration(
                    labelText: 'Pekerjaan *',
                    hintText: 'Contoh: Karyawan Swasta',
                    errorText: _fieldError('pekerjaan'),
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _noTeleponController,
                  enabled: !isSubmitting,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  style: AppTheme.tabularStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(20),
                  ],
                  validator: AppValidators.optionalPhone,
                  onChanged: (_) => _clearFieldError('no_telepon'),
                  decoration: InputDecoration(
                    labelText: 'No. Telepon (Opsional)',
                    hintText: 'Contoh: 081200000116',
                    errorText: _fieldError('no_telepon'),
                  ),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _statusWarga,
                  isExpanded: true,
                  items: _statusWargaOptions
                      .map(
                        (opt) => DropdownMenuItem<String>(
                          value: opt,
                          child: Text(opt),
                        ),
                      )
                      .toList(),
                  onChanged: isSubmitting
                      ? null
                      : (val) {
                          if (val != null) {
                            setState(() => _statusWarga = val);
                            _clearFieldError('status_warga');
                          }
                        },
                  validator: (value) =>
                      AppValidators.requiredField(value, 'Status warga'),
                  decoration: InputDecoration(
                    labelText: 'Status Warga *',
                    errorText: _fieldError('status_warga'),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _tanggalMasukDisplayController,
                  readOnly: true,
                  enabled: !isSubmitting,
                  onTap:
                      isSubmitting ? null : () => _pickDate(isBirthDate: false),
                  style: AppTheme.tabularStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  validator: (_) => _tanggalMasuk == null
                      ? 'Tanggal masuk wajib dipilih.'
                      : null,
                  decoration: InputDecoration(
                    labelText: 'Tanggal Masuk *',
                    hintText: 'Pilih tanggal masuk',
                    suffixIcon: const Icon(
                      Icons.calendar_today_outlined,
                      size: 18,
                    ),
                    errorText: _fieldError('tanggal_masuk'),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: isSubmitting ? null : _handleSubmit,
            child: isSubmitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(widget.submitLabel),
          ),
        ],
      ),
    );
  }

  Widget _buildNoKartuKeluargaBlockedView() {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: AppCard(
            padding: const EdgeInsets.all(24),
            backgroundColor: AppColors.surface,
            borderColor: AppColors.warning.withValues(alpha: 0.35),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.warningSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.warning_amber_rounded,
                    size: 30,
                    color: AppColors.warning,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Data Kartu Keluarga Belum Tersedia',
                  style: theme.textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Pengisian data warga tidak dapat dilanjutkan karena belum ada Kartu Keluarga terdaftar. Tambahkan data Kartu Keluarga terlebih dahulu.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _openCreateKartuKeluargaShortcut,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Tambah Kartu Keluarga'),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Kembali'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
