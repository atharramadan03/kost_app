import 'package:flutter/material.dart';
import '../../helpers/format_helper.dart';
import '../../model/kamar.dart';
import '../../model/penghuni.dart';
import '../../service/kamar_service.dart';
import '../../service/penghuni_service.dart';
import 'penghuni_detail.dart';

class PenghuniUpdateForm extends StatefulWidget {
  final Penghuni penghuni;

  const PenghuniUpdateForm({super.key, required this.penghuni});

  @override
  State<PenghuniUpdateForm> createState() => _PenghuniUpdateFormState();
}

class _PenghuniUpdateFormState extends State<PenghuniUpdateForm> {
  final _formKey = GlobalKey<FormState>();
  final _nikCtrl = TextEditingController();
  final _namaPenghuniCtrl = TextEditingController();
  final _noTelpCtrl = TextEditingController();
  final _asalKotaCtrl = TextEditingController();
  final _tglMasukCtrl = TextEditingController();

  List<Kamar> _allKamar = [];
  List<Kamar> _pilihanKamar = [];
  String? _selectedNomorKamar;
  String _selectedJumlahPenghuni = "1 Orang";
  bool _isLoadingKamar = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nikCtrl.text = widget.penghuni.nik;
    _namaPenghuniCtrl.text = widget.penghuni.namaPenghuni;
    _selectedNomorKamar = widget.penghuni.nomorKamar;
    _noTelpCtrl.text = widget.penghuni.noTelp;
    _tglMasukCtrl.text = widget.penghuni.tanggalMasuk.isNotEmpty
        ? widget.penghuni.tanggalMasuk
        : "${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}";
    if (widget.penghuni.asalKota.contains('•')) {
      final parts = widget.penghuni.asalKota.split('•');
      _selectedJumlahPenghuni = parts[0].trim();
      _asalKotaCtrl.text = parts.sublist(1).join('•').trim();
    } else {
      _selectedJumlahPenghuni = "1 Orang";
      _asalKotaCtrl.text = widget.penghuni.asalKota;
    }
    _loadKamarList();
  }

  Future<void> _loadKamarList() async {
    try {
      final list = await KamarService().listData();
      if (!mounted) return;
      setState(() {
        _allKamar = list;
        // Pilihan: kamar tersedia ATAU kamar yang sedang ditempati saat ini
        _pilihanKamar = list.where((k) {
          final isTersedia = k.statusKamar.trim().toLowerCase() == 'tersedia';
          final isCurrent = k.nomorKamar.trim().toLowerCase() ==
              widget.penghuni.nomorKamar.trim().toLowerCase();
          return isTersedia || isCurrent;
        }).toList();

        // Pastikan selectedNomorKamar valid di dropdown
        final found = _pilihanKamar.any(
          (k) => k.nomorKamar.trim().toLowerCase() == _selectedNomorKamar?.trim().toLowerCase(),
        );
        if (!found && _pilihanKamar.isNotEmpty) {
          _selectedNomorKamar = _pilihanKamar.first.nomorKamar;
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
          "Ubah Data Penghuni",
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
                // Header Banner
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
                          Icons.edit_note_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Perbarui Data ${widget.penghuni.namaPenghuni}",
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: primaryTeal,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              "Sesuaikan informasi kontak, nomor kamar yang ditempati, atau identitas domisili penyewa.",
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
                          const Text(
                            "Data Identitas Penyewa",
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: textTitle,
                            ),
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

                          _labelField("Kamar Kost (Pindah Kamar Tersedia)"),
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
              "Memuat daftar kamar...",
              style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
            ),
          ],
        ),
      );
    }

    if (_pilihanKamar.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF2F2),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFFECACA)),
        ),
        child: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Color(0xFFDC2626), size: 20),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                "Tidak ada data kamar yang dapat dipilih.",
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFFB91C1C)),
              ),
            ),
          ],
        ),
      );
    }

    return DropdownButtonFormField<String>(
      initialValue: _selectedNomorKamar,
      decoration: InputDecoration(
        hintText: "Pilih Kamar",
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
      items: _pilihanKamar.map((kamar) {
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
        });
      },
      validator: (val) {
        if (val == null || val.trim().isEmpty) return "Silakan pilih salah satu kamar";
        return null;
      },
    );
  }

  Widget _fieldJumlahPenghuni() {
    Kamar? currentKamar;
    try {
      currentKamar = _pilihanKamar.firstWhere(
        (k) => k.nomorKamar.trim().toLowerCase() == _selectedNomorKamar?.trim().toLowerCase(),
      );
    } catch (_) {}

    int maxCap = 2;
    if (currentKamar != null) {
      final tp = currentKamar.tipeKamar;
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

    final basePrice = int.tryParse(currentKamar?.hargaBulanan.replaceAll(RegExp(r'[^0-9]'), '') ?? '800000') ?? 800000;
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
        if (currentKamar != null) ...[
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

  Widget _tombolSimpan(Color primaryTeal) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryTeal,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        onPressed: _isLoading
            ? null
            : () async {
                if (_formKey.currentState!.validate()) {
                  setState(() => _isLoading = true);

                  final nomorKamarLama = widget.penghuni.nomorKamar.trim();
                  final nomorKamarBaru = _selectedNomorKamar!.trim();
                  final bool pindahKamar = nomorKamarLama.toLowerCase() != nomorKamarBaru.toLowerCase();

                  Penghuni penghuni = Penghuni(
                    nik: _nikCtrl.text.trim(),
                    namaPenghuni: _namaPenghuniCtrl.text.trim(),
                    nomorKamar: nomorKamarBaru,
                    noTelp: _noTelpCtrl.text.trim(),
                    asalKota: "$_selectedJumlahPenghuni • ${_asalKotaCtrl.text.trim()}",
                    tanggalMasuk: _tglMasukCtrl.text.trim(),
                  );

                  String id = widget.penghuni.id.toString();
                  try {
                    final value = await PenghuniService().ubah(penghuni, id);

                    // Jika terjadi perpindahan kamar:
                    if (pindahKamar) {
                      // 1. Kamar lama kembali 'Tersedia'
                      final kamarLamaList = _allKamar.where(
                        (k) => k.nomorKamar.trim().toLowerCase() == nomorKamarLama.toLowerCase(),
                      );
                      if (kamarLamaList.isNotEmpty) {
                        final kamarLama = kamarLamaList.first;
                        kamarLama.statusKamar = "Tersedia";
                        try {
                          await KamarService().ubah(kamarLama, kamarLama.id!);
                        } catch (_) {}
                      }

                      // 2. Kamar baru menjadi 'Terisi'
                      final kamarBaruList = _allKamar.where(
                        (k) => k.nomorKamar.trim().toLowerCase() == nomorKamarBaru.toLowerCase(),
                      );
                      if (kamarBaruList.isNotEmpty) {
                        final kamarBaru = kamarBaruList.first;
                        kamarBaru.statusKamar = "Terisi";
                        try {
                          await KamarService().ubah(kamarBaru, kamarBaru.id!);
                        } catch (_) {}
                      }
                    }

                    if (!mounted) return;
                    setState(() => _isLoading = false);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Data ${penghuni.namaPenghuni} berhasil diperbarui"),
                        backgroundColor: const Color(0xFF16A34A),
                      ),
                    );

                    Navigator.pop(context);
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
                        content: Text("Gagal memperbarui: $e"),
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
                    "Simpan Perubahan",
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

