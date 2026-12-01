import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/kartu_keluarga_model.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/kartu_keluarga_provider.dart';
import '../../providers/warga_provider.dart';
import '../../widgets/app_card.dart';

class KartuKeluargaCreateScreen extends StatelessWidget {
  const KartuKeluargaCreateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _KartuKeluargaFormScaffold(
      title: 'Tambah Kartu Keluarga',
      submitLabel: 'Simpan Kartu Keluarga',
    );
  }
}

class KartuKeluargaEditScreen extends StatelessWidget {
  const KartuKeluargaEditScreen({
    super.key,
    required this.kartuKeluarga,
  });

  final KartuKeluargaModel kartuKeluarga;

  @override
  Widget build(BuildContext context) {
    return _KartuKeluargaFormScaffold(
      title: 'Edit Kartu Keluarga',
      submitLabel: 'Simpan Perubahan',
      initialData: kartuKeluarga,
    );
  }
}

class _KartuKeluargaFormScaffold extends StatefulWidget {
  const _KartuKeluargaFormScaffold({
    required this.title,
    required this.submitLabel,
    this.initialData,
  });

  final String title;
  final String submitLabel;
  final KartuKeluargaModel? initialData;

  @override
  State<_KartuKeluargaFormScaffold> createState() =>
      _KartuKeluargaFormScaffoldState();
}

class _KartuKeluargaFormScaffoldState
    extends State<_KartuKeluargaFormScaffold> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nomorKkController;
  late final TextEditingController _namaKepalaController;
  late final TextEditingController _alamatController;
  late final TextEditingController _rtController;
  late final TextEditingController _rwController;
  late final TextEditingController _kelurahanController;
  late final TextEditingController _kecamatanController;
  late final TextEditingController _kotaController;
  late final TextEditingController _provinsiController;
  late final TextEditingController _kodePosController;

  Map<String, List<String>> _serverFieldErrors = {};
  String? _formErrorBanner;

  bool get _isEdit => widget.initialData != null;

  @override
  void initState() {
    super.initState();
    final kk = widget.initialData;
    _nomorKkController = TextEditingController(text: kk?.nomorKk ?? '');
    _namaKepalaController =
        TextEditingController(text: kk?.namaKepalaKeluarga ?? '');
    _alamatController = TextEditingController(text: kk?.alamat ?? '');
    _rtController = TextEditingController(text: kk?.rt ?? '');
    _rwController = TextEditingController(text: kk?.rw ?? '');
    _kelurahanController = TextEditingController(text: kk?.kelurahan ?? '');
    _kecamatanController = TextEditingController(text: kk?.kecamatan ?? '');
    _kotaController = TextEditingController(text: kk?.kotaKabupaten ?? '');
    _provinsiController = TextEditingController(text: kk?.provinsi ?? '');
    _kodePosController = TextEditingController(text: kk?.kodePos ?? '');
  }

  @override
  void dispose() {
    _nomorKkController.dispose();
    _namaKepalaController.dispose();
    _alamatController.dispose();
    _rtController.dispose();
    _rwController.dispose();
    _kelurahanController.dispose();
    _kecamatanController.dispose();
    _kotaController.dispose();
    _provinsiController.dispose();
    _kodePosController.dispose();
    super.dispose();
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

  Future<void> _handleSubmit() async {
    FocusScope.of(context).unfocus();

    setState(() {
      _serverFieldErrors = {};
      _formErrorBanner = null;
    });

    if (!(_formKey.currentState?.validate() ?? false)) return;

    final payload = KartuKeluargaPayload(
      nomorKk: _nomorKkController.text,
      namaKepalaKeluarga: _namaKepalaController.text,
      alamat: _alamatController.text,
      rt: _rtController.text,
      rw: _rwController.text,
      kelurahan: _kelurahanController.text,
      kecamatan: _kecamatanController.text,
      kotaKabupaten: _kotaController.text,
      provinsi: _provinsiController.text,
      kodePos: _kodePosController.text,
    );

    final kkProvider = context.read<KartuKeluargaProvider>();
    final dashboardProvider = context.read<DashboardProvider>();
    final wargaProvider = context.read<WargaProvider>();

    final result = _isEdit
        ? await kkProvider.update(widget.initialData!.id, payload)
        : await kkProvider.create(payload);

    if (!mounted) return;

    if (result.success) {
      dashboardProvider.fetchSummary(silent: true);
      if (_isEdit) {
        wargaProvider.fetchList(refresh: true);
        wargaProvider.refreshSelectedDetailIfLoaded();
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.message ??
                (_isEdit
                    ? 'Data Kartu Keluarga berhasil diperbarui.'
                    : 'Data Kartu Keluarga berhasil ditambahkan.'),
          ),
        ),
      );
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _serverFieldErrors = result.fieldErrors;
        _formErrorBanner = result.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting =
        context.select<KartuKeluargaProvider, bool>((p) => p.isSubmitting);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
      ),
      body: SafeArea(
        top: false,
        child: Form(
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
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Identitas Kartu Keluarga',
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Nomor KK wajib terdiri dari tepat 16 digit angka (gunakan data dummy).',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nomorKkController,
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
                        AppValidators.exact16Digits(value, 'Nomor KK'),
                    onChanged: (_) => _clearFieldError('nomor_kk'),
                    decoration: InputDecoration(
                      labelText: 'Nomor KK *',
                      hintText: 'Contoh: 3175000000000007',
                      errorText: _fieldError('nomor_kk'),
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _namaKepalaController,
                    enabled: !isSubmitting,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    maxLength: 150,
                    validator: (value) =>
                        AppValidators.requiredField(
                          value,
                          'Nama Kepala Keluarga',
                        ) ??
                        AppValidators.maxLength(
                          value,
                          150,
                          'Nama Kepala Keluarga',
                        ),
                    onChanged: (_) => _clearFieldError('nama_kepala_keluarga'),
                    decoration: InputDecoration(
                      labelText: 'Nama Kepala Keluarga *',
                      hintText: 'Masukkan nama kepala keluarga',
                      errorText: _fieldError('nama_kepala_keluarga'),
                      counterText: '',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Alamat Domisili',
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Lengkapi alamat sesuai wilayah administrasi kependudukan.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _alamatController,
                    enabled: !isSubmitting,
                    minLines: 2,
                    maxLines: 3,
                    textInputAction: TextInputAction.next,
                    validator: (value) =>
                        AppValidators.requiredField(value, 'Alamat'),
                    onChanged: (_) => _clearFieldError('alamat'),
                    decoration: InputDecoration(
                      labelText: 'Alamat Lengkap *',
                      hintText: 'Contoh: Jl. Melati Contoh No. 10',
                      alignLabelWithHint: true,
                      errorText: _fieldError('alamat'),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _rtController,
                          enabled: !isSubmitting,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                          style: AppTheme.tabularStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(5),
                          ],
                          validator: (value) =>
                              AppValidators.requiredField(value, 'RT') ??
                              AppValidators.maxLength(value, 5, 'RT'),
                          onChanged: (_) => _clearFieldError('rt'),
                          decoration: InputDecoration(
                            labelText: 'RT *',
                            hintText: '001',
                            errorText: _fieldError('rt'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _rwController,
                          enabled: !isSubmitting,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                          style: AppTheme.tabularStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(5),
                          ],
                          validator: (value) =>
                              AppValidators.requiredField(value, 'RW') ??
                              AppValidators.maxLength(value, 5, 'RW'),
                          onChanged: (_) => _clearFieldError('rw'),
                          decoration: InputDecoration(
                            labelText: 'RW *',
                            hintText: '002',
                            errorText: _fieldError('rw'),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _kelurahanController,
                    enabled: !isSubmitting,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    maxLength: 100,
                    validator: (value) =>
                        AppValidators.requiredField(value, 'Kelurahan') ??
                        AppValidators.maxLength(value, 100, 'Kelurahan'),
                    onChanged: (_) => _clearFieldError('kelurahan'),
                    decoration: InputDecoration(
                      labelText: 'Kelurahan *',
                      hintText: 'Contoh: Cempaka Contoh',
                      errorText: _fieldError('kelurahan'),
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _kecamatanController,
                    enabled: !isSubmitting,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    maxLength: 100,
                    validator: (value) =>
                        AppValidators.requiredField(value, 'Kecamatan') ??
                        AppValidators.maxLength(value, 100, 'Kecamatan'),
                    onChanged: (_) => _clearFieldError('kecamatan'),
                    decoration: InputDecoration(
                      labelText: 'Kecamatan *',
                      hintText: 'Contoh: Matraman Contoh',
                      errorText: _fieldError('kecamatan'),
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _kotaController,
                    enabled: !isSubmitting,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    maxLength: 100,
                    validator: (value) =>
                        AppValidators.requiredField(value, 'Kota/Kabupaten') ??
                        AppValidators.maxLength(value, 100, 'Kota/Kabupaten'),
                    onChanged: (_) => _clearFieldError('kota_kabupaten'),
                    decoration: InputDecoration(
                      labelText: 'Kota / Kabupaten *',
                      hintText: 'Contoh: Jakarta Timur',
                      errorText: _fieldError('kota_kabupaten'),
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _provinsiController,
                    enabled: !isSubmitting,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    maxLength: 100,
                    validator: (value) =>
                        AppValidators.requiredField(value, 'Provinsi') ??
                        AppValidators.maxLength(value, 100, 'Provinsi'),
                    onChanged: (_) => _clearFieldError('provinsi'),
                    decoration: InputDecoration(
                      labelText: 'Provinsi *',
                      hintText: 'Contoh: DKI Jakarta',
                      errorText: _fieldError('provinsi'),
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _kodePosController,
                    enabled: !isSubmitting,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    style: AppTheme.tabularStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    validator: AppValidators.optionalPostalCode,
                    onChanged: (_) => _clearFieldError('kode_pos'),
                    onFieldSubmitted: (_) => _handleSubmit(),
                    decoration: InputDecoration(
                      labelText: 'Kode Pos (Opsional)',
                      hintText: 'Contoh: 13110',
                      errorText: _fieldError('kode_pos'),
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
        ),
      ),
    );
  }
}
