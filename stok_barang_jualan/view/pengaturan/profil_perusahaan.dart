import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../../controller/profil_controller.dart';
import '../../models/profil_perusahaan.dart';
import '../../theme/app_colors.dart';

class ProfilPerusahaanPage extends StatefulWidget {
  const ProfilPerusahaanPage({super.key});

  @override
  State<ProfilPerusahaanPage> createState() => _ProfilPerusahaanPageState();
}

class _ProfilPerusahaanPageState extends State<ProfilPerusahaanPage> {
  // ================= CONSTANTS =================
  static const _labelStyle = TextStyle(fontSize: 12, color: AppColors.white);

  // ================= JSON DATA =================
  Map<String, dynamic> _dataWilayah = {};
  List<String> _negaraList = [];
  List<String> _provinsiList = [];
  List<String> _kotaList = [];

  String? _selectedNegara;
  String? _selectedProvinsi;
  String? _selectedKota;

  // ================= CONTROLLERS =================
  final _namaController = TextEditingController();
  final _industriController = TextEditingController();
  final _alamatController = TextEditingController();
  final ProfilController _profilController = ProfilController();
  String? _fotoPath;

  // ================= INIT & DISPOSE =================
  @override
  void initState() {
    super.initState();
    _loadNegaraProvinsi();
    _namaController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _namaController.dispose();
    _industriController.dispose();
    _alamatController.dispose();
    super.dispose();
  }

  bool _isDataValid() {
    return _namaController.text.isNotEmpty &&
        _selectedNegara != null &&
        _selectedProvinsi != null &&
        _selectedKota != null;
  }

  // ================= LOGIC =================
  Future<void> _loadNegaraProvinsi() async {
    try {
      final jsonString =
          await rootBundle.loadString('assets/data/negara_provinsi.json');
      final Map<String, dynamic> decodedJson = json.decode(jsonString);
      final profilData = await _profilController.getProfil();

      setState(() {
        _dataWilayah = decodedJson;
        _negaraList = _dataWilayah.keys.toList();

        if (profilData != null) {
          _namaController.text = profilData.namaPerusahaan;
          _industriController.text = profilData.jenisIndustri;
          _alamatController.text = profilData.alamat;
          _fotoPath = profilData.fotoPath;
          _selectedNegara = profilData.negara;

          if (_selectedNegara != null &&
              _dataWilayah.containsKey(_selectedNegara)) {
            final provMap = _dataWilayah[_selectedNegara] as Map<String, dynamic>;
            _provinsiList = provMap.keys.toList();
            _selectedProvinsi = profilData.provinsi;

            if (_selectedProvinsi != null &&
                provMap.containsKey(_selectedProvinsi)) {
              _kotaList = List<String>.from(provMap[_selectedProvinsi] ?? []);
              _selectedKota = profilData.kota;
            }
          }
        }
      });
    } catch (e) {
      debugPrint('ERROR saat memuat data wilayah: $e');
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (image == null) return;

    final directory = await getApplicationDocumentsDirectory();
    final fileName = 'logo_${DateTime.now().millisecondsSinceEpoch}${path.extension(image.path)}';
    final localImage = await File(image.path).copy('${directory.path}/$fileName');

    setState(() => _fotoPath = localImage.path);
  }

  Future<void> _simpanProfil() async {
    if (!_isDataValid()) return;

    final profil = ProfilPerusahaan(
      namaPerusahaan: _namaController.text,
      jenisIndustri: _industriController.text,
      negara: _selectedNegara ?? '',
      provinsi: _selectedProvinsi ?? '',
      kota: _selectedKota ?? '',
      alamat: _alamatController.text,
      fotoPath: _fotoPath,
    );

    await _profilController.simpanProfil(profil);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil Perusahaan Berhasil Diperbarui! ✨'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: const Text('Profil Perusahaan', style: TextStyle(color: AppColors.white)),
        iconTheme: const IconThemeData(color: AppColors.white),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsetsGeometry.symmetric(vertical: 115),
        child: Row(
          children: [
            _buildLeftPanel(context),
            _buildRightPanel(context),
          ],
        ),
      ),
    );
  }

  Widget _buildLeftPanel(BuildContext context) {
    final hasImage = _fotoPath != null && File(_fotoPath!).existsSync();
    return Container(
      width: 140,
      height: MediaQuery.of(context).size.height * 0.6,
      color: AppColors.tertiary,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: _pickImage,
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary, width: 2),
                image: hasImage
                    ? DecorationImage(
                        image: FileImage(File(_fotoPath!)),
                        fit: BoxFit.contain,
                      )
                    : null,
              ),
              child: hasImage
                  ? null
                  : const Icon(Icons.add_a_photo, size: 50, color: AppColors.disabled),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRightPanel(BuildContext context) {
    return Expanded(
      child: Container(
        height: MediaQuery.of(context).size.height * 0.6,
        padding: const EdgeInsets.fromLTRB(20, 40, 20, 20),
        decoration: const BoxDecoration(
          color: AppColors.primary,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Nama Perusahaan", style: _labelStyle),
              _lineField(_namaController),
              const SizedBox(height: 16),
              const Text("Jenis Industri", style: _labelStyle),
              _lineField(_industriController),
              const SizedBox(height: 24),
              _buildLocationSection(),
              const SizedBox(height: 32),
              _buildSimpanButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLocationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Lokasi Perusahaan:", style: _labelStyle),
        const SizedBox(height: 12),
        const Text("  Negara", style: _labelStyle),
        _dropdownField(
          value: _selectedNegara,
          items: _negaraList,
          onChanged: (val) => setState(() {
            _selectedNegara = val;
            _provinsiList = (_dataWilayah[val] as Map).keys.cast<String>().toList();
            _selectedProvinsi = null;
            _kotaList.clear();
            _selectedKota = null;
          }),
        ),
        const SizedBox(height: 12),
        const Text("  Provinsi", style: _labelStyle),
        _dropdownField(
          value: _selectedProvinsi,
          items: _provinsiList,
          onChanged: (val) => setState(() {
            _selectedProvinsi = val;
            _kotaList = List<String>.from((_dataWilayah[_selectedNegara] as Map)[val] ?? []);
            _selectedKota = null;
          }),
        ),
        const SizedBox(height: 12),
        const Text("  Kota", style: _labelStyle),
        _dropdownField(
          value: _selectedKota,
          items: _kotaList,
          onChanged: (val) => setState(() => _selectedKota = val),
        ),
        const SizedBox(height: 12),
        const Text("  Alamat", style: _labelStyle),
        _lineField(_alamatController),
      ],
    );
  }

  Widget _buildSimpanButton() {
    return Center(
      child: ElevatedButton(
        onPressed: _isDataValid() ? _simpanProfil : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.warning,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: AppColors.disabledBackground,
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: const Text("Simpan Profil", style: TextStyle(fontSize: 16)),
      ),
    );
  }

  // ================= WIDGETS HELPERS =================
  Widget _lineField(TextEditingController controller) {
    return TextFormField(
      style: const TextStyle(color: AppColors.white),
      controller: controller,
      decoration: const InputDecoration(
        isDense: true,
        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white70)),
        focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.white)),
      ),
    );
  }

  Widget _dropdownField({
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: (value != null && items.contains(value)) ? value : null,
      isExpanded: true,
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: items.isEmpty ? null : onChanged,
      style: const TextStyle(color: AppColors.white, fontSize: 12),
      dropdownColor: AppColors.accent,
      icon: const Icon(Icons.arrow_drop_down, color: AppColors.white),
      decoration: const InputDecoration(
        isDense: true,
        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white70)),
        focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.white)),
      ),
    );
  }
}
