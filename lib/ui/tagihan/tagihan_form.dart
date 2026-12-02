import 'package:flutter/material.dart';
import '../../model/tagihan.dart';
import '../../model/penghuni.dart';
import '../../service/penghuni_service.dart';
import '../../service/tagihan_service.dart';
import 'tagihan_detail.dart';

class TagihanForm extends StatefulWidget {
  const TagihanForm({super.key});

  @override
  State<TagihanForm> createState() => _TagihanFormState();
}

class _TagihanFormState extends State<TagihanForm> {
  final _formKey = GlobalKey<FormState>();
  final _nomorKamarCtrl = TextEditingController();
  final _namaPenghuniCtrl = TextEditingController();
  final _noTelpCtrl = TextEditingController();
  final _nominalCtrl = TextEditingController();
  final _tglJatuhTempoCtrl = TextEditingController();
  final _tglBayarCtrl = TextEditingController();

  String _selectedJumlahPenghuni = "1 Orang";
  String _selectedStatus = "Menunggu";
  bool _isLoading = false;

  final List<String> _listJumlahPenghuni = [
    "1 Orang",
    "2 Orang",
    "Keluarga (3-4 Orang)",
  ];

  List<Penghuni> _listPenghuni = [];

  @override
  void initState() {
    super.initState();
    _fetchPenghuniList();
    // Default tanggal jatuh tempo hari ini
    final now = DateTime.now();
    _tglJatuhTempoCtrl.text = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
  }

  Future<void> _fetchPenghuniList() async {
    try {
      final data = await PenghuniService().listData();
      if (mounted) {
        setState(() {
          _listPenghuni = data;
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _nomorKamarCtrl.dispose();
    _namaPenghuniCtrl.dispose();
    _noTelpCtrl.dispose();
    _nominalCtrl.dispose();
    _tglJatuhTempoCtrl.dispose();
    _tglBayarCtrl.dispose();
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
          "Buat Tagihan Baru",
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
                          Icons.receipt_long_rounded,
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
                              "Penerbitan Tagihan Sewa",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: primaryTeal,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              "Terbitkan tagihan sewa bulanan untuk penghuni kamar kost.",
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
                          if (_listPenghuni.isNotEmpty) ...[
                            _labelField("Pilih Cepat dari Penghuni Aktif"),
                            const SizedBox(height: 6),
                            _buildQuickPenghuniSelector(),
                            const SizedBox(height: 16),
                          ],

                          _labelField("Nomor Kamar"),
                          const SizedBox(height: 6),
                          _fieldNomorKamar(),
                          const SizedBox(height: 16),

                          _labelField("Nama Penyewa (Perwakilan)"),
                          const SizedBox(height: 6),
                          _fieldNamaPenghuni(),
                          const SizedBox(height: 16),

                          _labelField("Nomor Telepon / WhatsApp"),
                          const SizedBox(height: 6),
                          _fieldNoTelp(),
                          const SizedBox(height: 16),

                          _labelField("Kapasitas Hunian"),
                          const SizedBox(height: 6),
                          _fieldJumlahPenghuni(),
                          const SizedBox(height: 16),

                          _labelField("Nominal Tagihan (Rp)"),
                          const SizedBox(height: 6),
                          _fieldNominal(),
                          const SizedBox(height: 16),

                          _labelField("Tanggal Jatuh Tempo"),
                          const SizedBox(height: 6),
                          _fieldTanggalJatuhTempo(),
                          const SizedBox(height: 16),

                          _labelField("Status Awal Tagihan"),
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

  Widget _buildQuickPenghuniSelector() {
    return DropdownButtonFormField<Penghuni>(
      dropdownColor: Colors.white,
      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF64748B)),
      decoration: InputDecoration(
        hintText: "Pilih penghuni kost...",
        hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
        prefixIcon: const Icon(Icons.person_search_rounded, color: Color(0xFF64748B)),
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
      ),
      items: _listPenghuni.map((p) {
        return DropdownMenuItem<Penghuni>(
          value: p,
          child: Text(
            "${p.namaPenghuni} (Kamar ${p.nomorKamar})",
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        );
      }).toList(),
      onChanged: (penghuni) {
        if (penghuni != null) {
          setState(() {
            _nomorKamarCtrl.text = penghuni.nomorKamar;
            _namaPenghuniCtrl.text = penghuni.namaPenghuni;
            _noTelpCtrl.text = penghuni.noTelp;
            // Default estimasi nominal
            final isDeluxe = penghuni.nomorKamar.toUpperCase().startsWith("A");
            _nominalCtrl.text = isDeluxe ? "1200000" : "800000";
          });
        }
      },
    );
  }

  Widget _fieldNomorKamar() {
    return TextFormField(
      controller: _nomorKamarCtrl,
      decoration: InputDecoration(
        hintText: "Contoh: A-01 atau B-02",
        hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
        prefixIcon: const Icon(Icons.meeting_room_outlined, color: Color(0xFF64748B)),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF0F766E), width: 1.8)),
      ),
      validator: (val) {
        if (val == null || val.trim().isEmpty) return "Nomor kamar tidak boleh kosong";
        return null;
      },
    );
  }

  Widget _fieldNamaPenghuni() {
    return TextFormField(
      controller: _namaPenghuniCtrl,
      decoration: InputDecoration(
        hintText: "Nama perwakilan penyewa",
        hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
        prefixIcon: const Icon(Icons.person_outline_rounded, color: Color(0xFF64748B)),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF0F766E), width: 1.8)),
      ),
      validator: (val) {
        if (val == null || val.trim().isEmpty) return "Nama penyewa tidak boleh kosong";
        return null;
      },
    );
  }

  Widget _fieldNoTelp() {
    return TextFormField(
      controller: _noTelpCtrl,
      keyboardType: TextInputType.phone,
      decoration: InputDecoration(
        hintText: "Nomor WhatsApp (contoh: 081234567890)",
        hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
        prefixIcon: const Icon(Icons.phone_outlined, color: Color(0xFF64748B)),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF0F766E), width: 1.8)),
      ),
      validator: (val) {
        if (val == null || val.trim().isEmpty) return "Nomor telepon tidak boleh kosong";
        return null;
      },
    );
  }

  Widget _fieldJumlahPenghuni() {
    return DropdownButtonFormField<String>(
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
      ),
      items: _listJumlahPenghuni.map((j) {
        return DropdownMenuItem<String>(
          value: j,
          child: Text(j, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        );
      }).toList(),
      onChanged: (val) {
        if (val != null) setState(() => _selectedJumlahPenghuni = val);
      },
    );
  }

  Widget _fieldNominal() {
    return TextFormField(
      controller: _nominalCtrl,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        hintText: "Contoh: 1200000",
        hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
        prefixIcon: const Icon(Icons.payments_outlined, color: Color(0xFF64748B)),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF0F766E), width: 1.8)),
      ),
      validator: (val) {
        if (val == null || val.trim().isEmpty) return "Nominal tagihan tidak boleh kosong";
        return null;
      },
    );
  }

  Widget _fieldTanggalJatuhTempo() {
    return TextFormField(
      controller: _tglJatuhTempoCtrl,
      readOnly: true,
      onTap: () async {
        DateTime? picked = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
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
        prefixIcon: const Icon(Icons.calendar_today_outlined, color: Color(0xFF64748B)),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
      ),
    );
  }

  Widget _buildStatusSelector() {
    return Row(
      children: [
        Expanded(
          child: _statusChip("Menunggu", Icons.schedule_rounded, const Color(0xFFD97706), const Color(0xFFFEF3C7)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _statusChip("Lunas", Icons.check_circle_rounded, const Color(0xFF16A34A), const Color(0xFFDCFCE7)),
        ),
      ],
    );
  }

  Widget _statusChip(String status, IconData icon, Color color, Color bg) {
    final isSelected = _selectedStatus == status;
    return InkWell(
      onTap: () => setState(() => _selectedStatus = status),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? bg : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : const Color(0xFFE2E8F0),
            width: isSelected ? 1.8 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isSelected ? color : const Color(0xFF64748B), size: 18),
            const SizedBox(width: 8),
            Text(
              status,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? color : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
        onPressed: _isLoading ? null : _simpanTagihan,
        child: _isLoading
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : const Text("Terbitkan Tagihan", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _tombolBatal() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFFE2E8F0)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: () => Navigator.pop(context),
        child: const Text("Batal", style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
      ),
    );
  }

  Future<void> _simpanTagihan() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final now = DateTime.now();
    final todayStr = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";

    final tagihanBaru = Tagihan(
      nomorKamar: _nomorKamarCtrl.text.trim(),
      namaPenghuni: _namaPenghuniCtrl.text.trim(),
      noTelp: _noTelpCtrl.text.trim(),
      jumlahPenghuni: _selectedJumlahPenghuni,
      nominal: _nominalCtrl.text.trim(),
      tanggalJatuhTempo: _tglJatuhTempoCtrl.text.trim(),
      tanggalBayar: _selectedStatus == "Lunas" ? todayStr : "",
      statusTagihan: _selectedStatus,
    );

    try {
      final hasil = await TagihanService().simpan(tagihanBaru);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Tagihan baru berhasil diterbitkan!"),
            backgroundColor: Color(0xFF16A34A),
          ),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => TagihanDetail(tagihan: hasil)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal menyimpan tagihan: $e"), backgroundColor: const Color(0xFFDC2626)),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
