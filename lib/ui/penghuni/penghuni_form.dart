import 'package:flutter/material.dart';
import '../../helpers/format_helper.dart';
import '../../model/kamar.dart';
import '../../model/penghuni.dart';
import '../../model/tagihan.dart';
import '../../service/kamar_service.dart';
import '../../service/penghuni_service.dart';
import '../../service/tagihan_service.dart';
import 'penghuni_detail.dart';

class PenghuniForm extends StatefulWidget {
  const PenghuniForm({super.key});

  @override
  State<PenghuniForm> createState() => _PenghuniFormState();
}

class _PenghuniFormState extends State<PenghuniForm> {
  final _formKey = GlobalKey<FormState>();
  final _nikCtrl = TextEditingController();
  final _namaPenghuniCtrl = TextEditingController();
  final _noTelpCtrl = TextEditingController();
  final _asalKotaCtrl = TextEditingController();
  final _tglMasukCtrl = TextEditingController();
  final _tglJatuhTempoCtrl = TextEditingController();

  List<Kamar> _kamarTersedia = [];
  Kamar? _selectedKamar;
  String? _selectedNomorKamar;
  String _selectedJumlahPenghuni = "1 Orang";
  bool _isLoadingKamar = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _tglMasukCtrl.text =
        "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
    _tglJatuhTempoCtrl.text =
        "${now.year}-${now.month.toString().padLeft(2, '0')}-10";
    _loadKamarTersedia();
  }

  Future<void> _loadKamarTersedia() async {
    try {
      final list = await KamarService().listData();
      if (!mounted) return;
      setState(() {
        _kamarTersedia = list
            .where((k) => k.statusKamar.trim().toLowerCase() == 'tersedia')
            .toList();
        if (_kamarTersedia.isNotEmpty && _selectedNomorKamar == null) {
          _selectedNomorKamar = _kamarTersedia.first.nomorKamar;
          _selectedKamar = _kamarTersedia.first;
        }
        _isLoadingKamar = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingKamar = false);
    }
  }

  @override
  void dispose() {
    _nikCtrl.dispose();
    _namaPenghuniCtrl.dispose();
    _noTelpCtrl.dispose();
    _asalKotaCtrl.dispose();
    _tglMasukCtrl.dispose();
    _tglJatuhTempoCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const primaryTeal = Color(0xFF0F766E);
    const bgSlate = Color(0xFFF8FAFC);
    const borderOutline = Color(0xFFE2E8F0);
    const textTitle = Color(0xFF0F172A);

    return Scaffold(
      backgroundColor: bgSlate,
      appBar: AppBar(
        backgroundColor: bgSlate,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: textTitle),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Tambah Penghuni Baru",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: textTitle,
          ),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 580),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Banner Sesuai Stitch
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6F4F1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: primaryTeal,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.person_add_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              "Registrasi Penghuni Baru",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: primaryTeal,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              "Lengkapi data identitas penyewa untuk pendataan hunian kost terpusat.",
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF334155),
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Form Card
                Card(
                  elevation: 0,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: const BorderSide(color: borderOutline),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: const [
                              Text(
                                "Data Identitas Penyewa",
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: textTitle,
                                ),
                              ),
                              Text(
                                "* Wajib diisi",
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFD97706),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),

                          _labelField("NIK / No. KTP"),
                          const SizedBox(height: 6),
                          _fieldNik(),
                          const SizedBox(height: 16),

                          _labelField("Nama Lengkap"),
                          const SizedBox(height: 6),
                          _fieldNamaPenghuni(),
                          const SizedBox(height: 16),

                          _labelField("Kamar Kost (Hanya Yang Tersedia)"),
                          const SizedBox(height: 6),
                          _fieldNomorKamar(),
                          const SizedBox(height: 16),

                          _labelField("Jumlah Orang / Penghuni di Kamar"),
                          const SizedBox(height: 6),
                          _fieldJumlahPenghuni(),
                          const SizedBox(height: 16),

                          _labelField("No. Telepon / WhatsApp"),
                          const SizedBox(height: 6),
                          _fieldNoTelp(),
                          const SizedBox(height: 16),

                          _labelField("Asal Kota / Domisili KTP"),
                          const SizedBox(height: 6),
                          _fieldAsalKota(),
                          const SizedBox(height: 16),

                          _labelField("Tanggal Masuk Kost"),
                          const SizedBox(height: 6),
                          _fieldTanggalMasuk(),
                          const SizedBox(height: 16),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: const [
                              Text(
                                "Tanggal Jatuh Tempo Tagihan",
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: textTitle,
                                ),
                              ),
                              Text(
                                "Bisa diatur untuk test",
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: primaryTeal,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          _fieldTanggalJatuhTempo(),
                          const SizedBox(height: 8),
                          _buildTestingHint(),
                          const SizedBox(height: 26),

                          _tombolSimpan(primaryTeal),
                          const SizedBox(height: 12),
                          _tombolBatal(),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _labelField(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Color(0xFF0F172A),
      ),
    );
  }

  Widget _fieldNik() {
    return TextFormField(
      controller: _nikCtrl,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        hintText: "Contoh: 3275012345670001",
        hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
        prefixIcon: const Icon(Icons.credit_card_rounded, color: Color(0xFF64748B)),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF0F766E), width: 1.8),
        ),
      ),
      validator: (val) {
        if (val == null || val.trim().isEmpty) return "NIK tidak boleh kosong";
        return null;
      },
    );
  }

  Widget _fieldNamaPenghuni() {
    return TextFormField(
      controller: _namaPenghuniCtrl,
      decoration: InputDecoration(
        hintText: "Contoh: Budi Santoso",
        hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
        prefixIcon: const Icon(Icons.person_outline_rounded, color: Color(0xFF64748B)),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF0F766E), width: 1.8),
        ),
      ),
      validator: (val) {
        if (val == null || val.trim().isEmpty) return "Nama penghuni tidak boleh kosong";
        return null;
      },
    );
  }

  Widget _fieldNomorKamar() {
    if (_isLoadingKamar) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: const Row(
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF0F766E)),
            ),
            SizedBox(width: 12),
            Text(
              "Memuat daftar kamar tersedia...",
              style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
            ),
          ],
        ),
      );
    }

    if (_kamarTersedia.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF2F2),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFFECACA)),
        ),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.warning_amber_rounded, color: Color(0xFFDC2626), size: 20),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                "Semua kamar kost sedang terisi penuh. Tambahkan unit kamar baru terlebih dahulu di menu Data Kamar.",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFB91C1C),
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return DropdownButtonFormField<String>(
      initialValue: _selectedNomorKamar,
      decoration: InputDecoration(
        hintText: "Pilih Kamar yang Tersedia",
        hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
        prefixIcon: const Icon(Icons.meeting_room_outlined, color: Color(0xFF64748B)),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF0F766E), width: 1.8),
        ),
      ),
      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF64748B)),
      dropdownColor: Colors.white,
      items: _kamarTersedia.map((kamar) {
        return DropdownMenuItem<String>(
          value: kamar.nomorKamar,
          child: Text(
            kamar.tipeKamar.isNotEmpty ? "${kamar.nomorKamar} (${kamar.tipeKamar})" : kamar.nomorKamar,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0F172A),
            ),
          ),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedNomorKamar = value;
          _selectedKamar = _kamarTersedia.firstWhere(
            (k) => k.nomorKamar == value,
            orElse: () => _kamarTersedia.first,
          );
        });
      },
      validator: (val) {
        if (val == null || val.trim().isEmpty) return "Silakan pilih salah satu kamar";
        return null;
      },
    );
  }

  Widget _fieldJumlahPenghuni() {
    int maxCap = 2;
    if (_selectedKamar != null) {
      final tp = _selectedKamar!.tipeKamar;
      if (tp.contains("4")) {
        maxCap = 4;
      } else if (tp.contains("3")) {
        maxCap = 3;
      } else if (tp.contains("2")) {
        maxCap = 2;
      } else if (tp.contains("1")) {
        maxCap = 1;
      }
    }

    final options = List.generate(maxCap, (i) => "${i + 1} Orang");
    if (!options.contains(_selectedJumlahPenghuni)) {
      _selectedJumlahPenghuni = "1 Orang";
    }

    final basePrice = int.tryParse(_selectedKamar?.hargaBulanan.replaceAll(RegExp(r'[^0-9]'), '') ?? '800000') ?? 800000;
    final int extraCount = int.tryParse(_selectedJumlahPenghuni.replaceAll(RegExp(r'[^0-9]'), '')) ?? 1;
    final extraFee = (extraCount > 1) ? (extraCount - 1) * 200000 : 0;
    final totalSewa = basePrice + extraFee;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          initialValue: _selectedJumlahPenghuni,
          dropdownColor: Colors.white,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF64748B)),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.group_outlined, color: Color(0xFF64748B)),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF0F766E), width: 1.8)),
          ),
          items: options.map((opt) {
            final count = int.tryParse(opt.replaceAll(RegExp(r'[^0-9]'), '')) ?? 1;
            final fee = (count > 1) ? " (+${FormatHelper.rupiah(((count - 1) * 200000).toString())})" : " (Normal)";
            return DropdownMenuItem<String>(
              value: opt,
              child: Text(
                "$opt$fee",
                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
              ),
            );
          }).toList(),
          onChanged: (val) {
            if (val != null) setState(() => _selectedJumlahPenghuni = val);
          },
        ),
        if (_selectedKamar != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFE6F4F1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.calculate_outlined, size: 16, color: Color(0xFF0F766E)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "Total Sewa: ${FormatHelper.rupiah(totalSewa.toString())}/bln ${extraFee > 0 ? '(+${FormatHelper.rupiah(extraFee.toString())})' : ''}",
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F766E),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _fieldNoTelp() {
    return TextFormField(
      controller: _noTelpCtrl,
      keyboardType: TextInputType.phone,
      decoration: InputDecoration(
        hintText: "Contoh: 081234567890",
        hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
        prefixIcon: const Icon(Icons.phone_outlined, color: Color(0xFF64748B)),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF0F766E), width: 1.8),
        ),
      ),
      validator: (val) {
        if (val == null || val.trim().isEmpty) return "Nomor telepon tidak boleh kosong";
        return null;
      },
    );
  }

  Widget _fieldAsalKota() {
    return TextFormField(
      controller: _asalKotaCtrl,
      decoration: InputDecoration(
        hintText: "Contoh: Bandung",
        hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
        prefixIcon: const Icon(Icons.location_city_outlined, color: Color(0xFF64748B)),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF0F766E), width: 1.8),
        ),
      ),
      validator: (val) {
        if (val == null || val.trim().isEmpty) return "Asal kota tidak boleh kosong";
        return null;
      },
    );
  }

  Widget _fieldTanggalMasuk() {
    return TextFormField(
      controller: _tglMasukCtrl,
      readOnly: true,
      onTap: () async {
        DateTime? picked = await showDatePicker(
          context: context,
          initialDate: DateTime.tryParse(_tglMasukCtrl.text) ?? DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime(2035),
        );
        if (picked != null) {
          setState(() {
            _tglMasukCtrl.text =
                "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
          });
        }
      },
      decoration: InputDecoration(
        hintText: "YYYY-MM-DD",
        hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
        prefixIcon: const Icon(Icons.login_rounded, color: Color(0xFF0F766E)),
        suffixIcon: const Icon(Icons.calendar_month_outlined, color: Color(0xFF64748B), size: 20),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF0F766E), width: 1.8)),
      ),
    );
  }

  Widget _fieldTanggalJatuhTempo() {
    return TextFormField(
      controller: _tglJatuhTempoCtrl,
      readOnly: true,
      onTap: () async {
        DateTime? picked = await showDatePicker(
          context: context,
          initialDate: DateTime.tryParse(_tglJatuhTempoCtrl.text) ?? DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime(2035),
        );
        if (picked != null) {
          setState(() {
            _tglJatuhTempoCtrl.text =
                "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
          });
        }
      },
      decoration: InputDecoration(
        hintText: "YYYY-MM-DD",
        hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
        prefixIcon: const Icon(Icons.event_note_rounded, color: Color(0xFFD97706)),
        suffixIcon: const Icon(Icons.calendar_month_outlined, color: Color(0xFF64748B), size: 20),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF0F766E), width: 1.8)),
      ),
    );
  }

  Widget _buildTestingHint() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Row(
            children: [
              Icon(Icons.science_outlined, size: 16, color: Color(0xFF0F766E)),
              SizedBox(width: 6),
              Text(
                "Panduan Pengujian Status Tagihan:",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F766E),
                ),
              ),
            ],
          ),
          SizedBox(height: 6),
          Text(
            "• Pilih tanggal lampau (> 5 hari lalu) untuk menguji status LEWAT TEMPO (Merah).\n"
            "• Pilih tanggal 1 s/d 5 hari lalu untuk menguji status MASA TOLERANSI (Kuning).\n"
            "• Pilih tanggal hari ini / masa depan untuk menguji status MENUNGGU PEMBAYARAN.",
            style: TextStyle(fontSize: 11.5, color: Color(0xFF475569), height: 1.35),
          ),
        ],
      ),
    );
  }

  Widget _tombolSimpan(Color primaryTeal) {
    final bool disabled = _kamarTersedia.isEmpty && !_isLoadingKamar;

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryTeal,
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFCBD5E1),
          disabledForegroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        onPressed: (_isLoading || disabled)
            ? null
            : () async {
                if (_formKey.currentState!.validate()) {
                  setState(() => _isLoading = true);

                  final basePrice = int.tryParse(_selectedKamar?.hargaBulanan.replaceAll(RegExp(r'[^0-9]'), '') ?? '800000') ?? 800000;
                  final int extraCount = int.tryParse(_selectedJumlahPenghuni.replaceAll(RegExp(r'[^0-9]'), '')) ?? 1;
                  final extraFee = (extraCount > 1) ? (extraCount - 1) * 200000 : 0;
                  final totalSewa = basePrice + extraFee;

                  Penghuni penghuni = Penghuni(
                    nik: _nikCtrl.text.trim(),
                    namaPenghuni: _namaPenghuniCtrl.text.trim(),
                    nomorKamar: _selectedNomorKamar!,
                    noTelp: _noTelpCtrl.text.trim(),
                    asalKota: "$_selectedJumlahPenghuni • ${_asalKotaCtrl.text.trim()}",
                    tanggalMasuk: _tglMasukCtrl.text.trim(),
                  );

                  try {
                    final value = await PenghuniService().simpan(penghuni);

                    // Sinkronisasi otomatis: ubah status kamar menjadi 'Terisi'
                    if (_selectedKamar != null && _selectedKamar!.id != null) {
                      _selectedKamar!.statusKamar = "Terisi";
                      try {
                        await KamarService().ubah(_selectedKamar!, _selectedKamar!.id!);
                      } catch (_) {
                        // Sinkronisasi kamar fallback aman
                      }
                    }

                    // Sinkronisasi otomatis: terbitkan tagihan sewa perdana dengan tanggal jatuh tempo yang ditentukan
                    try {
                      final jatuhTempoStr = _tglJatuhTempoCtrl.text.trim().isNotEmpty
                          ? _tglJatuhTempoCtrl.text.trim()
                          : "${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-10";
                      final tagihanPerdana = Tagihan(
                        nomorKamar: penghuni.nomorKamar,
                        namaPenghuni: penghuni.namaPenghuni,
                        noTelp: penghuni.noTelp,
                        jumlahPenghuni: _selectedJumlahPenghuni,
                        nominal: totalSewa.toString(),
                        tanggalJatuhTempo: jatuhTempoStr,
                        tanggalBayar: "",
                        statusTagihan: "Menunggu",
                      );
                      await TagihanService().simpan(tagihanPerdana);
                    } catch (_) {
                      // Fallback aman jika MockAPI tagihan lambat
                    }

                    if (!mounted) return;
                    setState(() => _isLoading = false);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Penghuni ${penghuni.namaPenghuni} berhasil menempati kamar ${penghuni.nomorKamar}"),
                        backgroundColor: const Color(0xFF16A34A),
                      ),
                    );

                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PenghuniDetail(penghuni: value),
                      ),
                    );
                  } catch (e) {
                    if (!mounted) return;
                    setState(() => _isLoading = false);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Gagal menyimpan: $e"),
                        backgroundColor: const Color(0xFFDC2626),
                      ),
                    );
                  }
                }
              },
        child: _isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle_outline_rounded, size: 20),
                  SizedBox(width: 8),
                  Text(
                    "Simpan Data Penghuni",
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _tombolBatal() {
    return SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text(
          "Batalkan",
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF64748B),
          ),
        ),
      ),
    );
  }
}

