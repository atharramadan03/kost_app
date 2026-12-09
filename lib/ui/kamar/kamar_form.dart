import 'package:flutter/material.dart';
import '../../helpers/format_helper.dart';
import '../../model/kamar.dart';
import '../../service/kamar_service.dart';
import 'kamar_detail.dart';

class KamarForm extends StatefulWidget {
  const KamarForm({super.key});

  @override
  State<KamarForm> createState() => _KamarFormState();
}

class _KamarFormState extends State<KamarForm> {
  final _formKey = GlobalKey<FormState>();
  final _nomorKamarCtrl = TextEditingController();
  final _hargaBulananCtrl = TextEditingController();
  String _selectedTipe = "Standar";
  final List<String> _listTipeKamar = ["Standar", "Tipe A", "Tipe B", "Deluxe"];
  String _selectedKapasitas = "Maks. 1 Orang";
  final List<String> _listKapasitas = [
    "Maks. 1 Orang",
    "Maks. 2 Orang",
    "Maks. 3 Orang",
    "Maks. 4 Orang",
  ];
  String _selectedStatus = "Tersedia";
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _hargaBulananCtrl.text = "800000";
  }

  @override
  void dispose() {
    _nomorKamarCtrl.dispose();
    _hargaBulananCtrl.dispose();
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
          "Tambah Kamar Baru",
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
                // Banner Informasi Header Sesuai Stitch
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
                          Icons.meeting_room_rounded,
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
                              "Data Unit Baru",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: primaryTeal,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              "Pastikan nomor kamar dan tarif bulanan sesuai sebelum kamar dipublikasikan.",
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
                                "Informasi Utama",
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

                          _labelField("Nomor Kamar"),
                          const SizedBox(height: 6),
                          _fieldNomorKamar(),
                          const SizedBox(height: 16),

                          _labelField("Tipe & Fasilitas Kamar"),
                          const SizedBox(height: 6),
                          _fieldTipeKamar(),
                          const SizedBox(height: 16),

                          _labelField("Kapasitas Maksimal Penghuni"),
                          const SizedBox(height: 6),
                          _fieldKapasitasMaksimal(),
                          const SizedBox(height: 16),

                          _labelField("Harga Bulanan (Rp)"),
                          const SizedBox(height: 6),
                          _fieldHargaBulanan(),
                          const SizedBox(height: 18),

                          _labelField("Status Kamar Awal"),
                          const SizedBox(height: 8),
                          _buildStatusSelector(),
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

  Widget _fieldNomorKamar() {
    return TextFormField(
      controller: _nomorKamarCtrl,
      decoration: InputDecoration(
        hintText: "Contoh: A-01",
        hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
        prefixIcon: const Icon(Icons.tag_rounded, color: Color(0xFF64748B)),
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
        if (val == null || val.trim().isEmpty) return "Nomor kamar tidak boleh kosong";
        return null;
      },
    );
  }

  Widget _fieldTipeKamar() {
    return DropdownButtonFormField<String>(
      initialValue: _selectedTipe,
      dropdownColor: Colors.white,
      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF64748B)),
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.king_bed_outlined, color: Color(0xFF64748B)),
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
      items: _listTipeKamar.map((tipe) {
        String desc = "Non-AC / Kipas";
        if (tipe == "Deluxe") desc = "Full Furnished / AC";
        if (tipe == "Tipe A") desc = "KM Dalam / AC";
        if (tipe == "Tipe B") desc = "KM Luar / AC";
        return DropdownMenuItem<String>(
          value: tipe,
          child: Row(
            children: [
              Text(
                tipe,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                "($desc)",
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
        );
      }).toList(),
      onChanged: (val) {
        if (val != null) {
          setState(() {
            _selectedTipe = val;
            if (val == "Standar") {
              _selectedKapasitas = "Maks. 1 Orang";
              _hargaBulananCtrl.text = "800000";
            } else if (val == "Tipe B") {
              _selectedKapasitas = "Maks. 2 Orang";
              _hargaBulananCtrl.text = "1000000";
            } else if (val == "Tipe A") {
              _selectedKapasitas = "Maks. 2 Orang";
              _hargaBulananCtrl.text = "1300000";
            } else if (val == "Deluxe") {
              _selectedKapasitas = "Maks. 2 Orang";
              _hargaBulananCtrl.text = "1600000";
            }
          });
        }
      },
    );
  }

  Widget _fieldKapasitasMaksimal() {
    return DropdownButtonFormField<String>(
      initialValue: _selectedKapasitas,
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
      items: _listKapasitas.map((k) {
        return DropdownMenuItem<String>(
          value: k,
          child: Text(k, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
        );
      }).toList(),
      onChanged: (val) {
        if (val != null) setState(() => _selectedKapasitas = val);
      },
    );
  }

  Widget _fieldHargaBulanan() {
    return TextFormField(
      controller: _hargaBulananCtrl,
      keyboardType: TextInputType.number,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: "Contoh: 1200000",
        hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
        helperText: _hargaBulananCtrl.text.isNotEmpty
            ? "Format: ${FormatHelper.rupiah(_hargaBulananCtrl.text)}"
            : "Format: Rp 0",
        helperStyle: const TextStyle(color: Color(0xFF0F766E), fontWeight: FontWeight.bold),
        prefixIcon: const Icon(Icons.payments_outlined, color: Color(0xFF64748B)),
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
        if (val == null || val.trim().isEmpty) return "Harga bulanan tidak boleh kosong";
        return null;
      },
    );
  }

  Widget _buildStatusSelector() {
    final bool isTersedia = _selectedStatus == "Tersedia";

    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: () {
              setState(() {
                _selectedStatus = "Tersedia";
              });
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isTersedia ? const Color(0xFFDCFCE7) : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isTersedia ? const Color(0xFF16A34A) : const Color(0xFFE2E8F0),
                  width: isTersedia ? 1.5 : 1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    size: 18,
                    color: isTersedia ? const Color(0xFF166534) : const Color(0xFF94A3B8),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "Tersedia",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isTersedia ? const Color(0xFF166534) : const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: InkWell(
            onTap: () {
              setState(() {
                _selectedStatus = "Terisi";
              });
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: !isTersedia ? const Color(0xFFFEF3C7) : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: !isTersedia ? const Color(0xFFD97706) : const Color(0xFFE2E8F0),
                  width: !isTersedia ? 1.5 : 1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.person_outline_rounded,
                    size: 18,
                    color: !isTersedia ? const Color(0xFF92400E) : const Color(0xFF94A3B8),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "Terisi",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: !isTersedia ? const Color(0xFF92400E) : const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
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

                  Kamar kamar = Kamar(
                    nomorKamar: _nomorKamarCtrl.text.trim(),
                    tipeKamar: "$_selectedTipe • $_selectedKapasitas",
                    hargaBulanan: _hargaBulananCtrl.text.trim(),
                    statusKamar: _selectedStatus,
                  );

                  try {
                    final value = await KamarService().simpan(kamar);
                    if (!mounted) return;
                    setState(() => _isLoading = false);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Kamar ${kamar.nomorKamar} berhasil ditambahkan"),
                        backgroundColor: const Color(0xFF16A34A),
                      ),
                    );

                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => KamarDetail(kamar: value),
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
                    "Simpan Data Kamar",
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
