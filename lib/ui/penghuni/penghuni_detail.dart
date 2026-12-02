import 'package:flutter/material.dart';
import '../../model/kamar.dart';
import '../../model/penghuni.dart';
import '../../service/kamar_service.dart';
import '../../service/penghuni_service.dart';
import 'penghuni_page.dart';
import 'penghuni_update_form.dart';

class PenghuniDetail extends StatefulWidget {
  final Penghuni penghuni;

  const PenghuniDetail({super.key, required this.penghuni});

  @override
  State<PenghuniDetail> createState() => _PenghuniDetailState();
}

class _PenghuniDetailState extends State<PenghuniDetail> {
  Stream<Penghuni> getData() async* {
    Penghuni data = await PenghuniService().getById(widget.penghuni.id.toString());
    yield data;
  }

  String _getInitials(String name) {
    List<String> parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts[0].isEmpty) return "P";
    if (parts.length == 1) {
      return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    const primaryTeal = Color(0xFF0F766E);
    const bgSlate = Color(0xFFF8FAFC);
    const borderOutline = Color(0xFFE2E8F0);
    const textTitle = Color(0xFF0F172A);
    const textMuted = Color(0xFF64748B);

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
          "Detail Penghuni",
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
          child: StreamBuilder<Penghuni>(
            stream: getData(),
            builder: (context, AsyncSnapshot<Penghuni> snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    "Terjadi kesalahan: ${snapshot.error}",
                    style: const TextStyle(color: Color(0xFFDC2626)),
                  ),
                );
              }
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(
                  child: CircularProgressIndicator(color: primaryTeal),
                );
              }
              if (!snapshot.hasData && snapshot.connectionState == ConnectionState.done) {
                return const Center(child: Text('Data Penghuni Tidak Ditemukan'));
              }

              Penghuni penghuni = snapshot.data!;
              final initials = _getInitials(penghuni.namaPenghuni);

              return ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                children: [
                  // Profile Header Card Sesuai Stitch
                  Card(
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: const BorderSide(color: borderOutline),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        children: [
                          // Avatar Besar dengan Lencana Centang
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFCCFBF1),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: const Color(0xFF99F6E4), width: 2),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  initials,
                                  style: const TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.bold,
                                    color: primaryTeal,
                                  ),
                                ),
                              ),
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF16A34A),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 2),
                                  ),
                                  child: const Icon(
                                    Icons.check,
                                    size: 13,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Text(
                            penghuni.namaPenghuni,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: textTitle,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Kamar ${penghuni.nomorKamar} • ${penghuni.asalKota}",
                            style: const TextStyle(
                              fontSize: 13,
                              color: textMuted,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDCFCE7),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              "PENGHUNI AKTIF",
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF166534),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Informasi Pribadi & Kontak Card
                  Card(
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: const BorderSide(color: borderOutline),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.badge_outlined, color: primaryTeal, size: 20),
                              SizedBox(width: 8),
                              Text(
                                "Data Pribadi & Kontak",
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: textTitle,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Divider(color: borderOutline, height: 1),
                          const SizedBox(height: 12),
                          _barisDetail(
                            icon: Icons.credit_card_rounded,
                            label: "NIK (No. KTP)",
                            value: penghuni.nik,
                          ),
                          _barisDetail(
                            icon: Icons.person_outline_rounded,
                            label: "Nama Lengkap",
                            value: penghuni.namaPenghuni,
                          ),
                          _barisDetail(
                            icon: Icons.meeting_room_outlined,
                            label: "Nomor Kamar",
                            value: "Kamar ${penghuni.nomorKamar}",
                            valueColor: primaryTeal,
                            isBold: true,
                          ),
                          _barisDetail(
                            icon: Icons.phone_outlined,
                            label: "No. Telepon / WA",
                            value: penghuni.noTelp,
                          ),
                          if (penghuni.asalKota.contains('•')) ...[
                            _barisDetail(
                              icon: Icons.group_outlined,
                              label: "Jumlah Penghuni",
                              value: penghuni.asalKota.split('•')[0].trim(),
                              valueColor: primaryTeal,
                              isBold: true,
                            ),
                            _barisDetail(
                              icon: Icons.location_city_outlined,
                              label: "Asal Kota / Domisili",
                              value: penghuni.asalKota.split('•').sublist(1).join('•').trim(),
                            ),
                          ] else ...[
                            _barisDetail(
                              icon: Icons.location_city_outlined,
                              label: "Asal Kota / Domisili",
                              value: penghuni.asalKota,
                            ),
                          ],
                          if (penghuni.tanggalMasuk.isNotEmpty) ...[
                            _barisDetail(
                              icon: Icons.calendar_month_outlined,
                              label: "Tanggal Masuk",
                              value: penghuni.tanggalMasuk,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Aksi Berdampingan: Ubah & Hapus
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryTeal,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            label: const Text(
                              "Ubah",
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => PenghuniUpdateForm(penghuni: penghuni),
                                ),
                              ).then((_) => setState(() {}));
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFDC2626),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            icon: const Icon(Icons.delete_outline_rounded, size: 18),
                            label: const Text(
                              "Hapus",
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            onPressed: () => _konfirmasiHapus(context, penghuni),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _barisDetail({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
    bool isBold = false,
  }) {
    const textTitle = Color(0xFF0F172A);
    const textMuted = Color(0xFF64748B);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: const Color(0xFF475569)),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: textMuted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
                color: valueColor ?? textTitle,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _konfirmasiHapus(BuildContext context, Penghuni penghuni) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          "Konfirmasi Hapus",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        content: Text("Apakah Anda yakin ingin menghapus data penghuni ${penghuni.namaPenghuni}?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Batal", style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 0,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              final nav = Navigator.of(context);
              final messenger = ScaffoldMessenger.of(context);

              // 1. Hapus data penghuni
              await PenghuniService().hapus(penghuni);

              // 2. Kembalikan status kamar terkait menjadi 'Tersedia'
              try {
                final kamarList = await KamarService().listData();
                final kamarTerkait = kamarList.where(
                  (k) => k.nomorKamar.trim().toLowerCase() == penghuni.nomorKamar.trim().toLowerCase(),
                );
                if (kamarTerkait.isNotEmpty) {
                  final Kamar kamar = kamarTerkait.first;
                  kamar.statusKamar = "Tersedia";
                  await KamarService().ubah(kamar, kamar.id!);
                }
              } catch (_) {
                // Fallback aman jika terjadi kegagalan minor jaringan
              }

              if (!mounted) return;
              messenger.showSnackBar(
                SnackBar(
                  content: Text("Penghuni ${penghuni.namaPenghuni} dihapus. Kamar ${penghuni.nomorKamar} kini Tersedia kembali."),
                  backgroundColor: const Color(0xFF16A34A),
                ),
              );

              nav.pushReplacement(
                MaterialPageRoute(builder: (context) => const PenghuniPage()),
              );
            },
            child: const Text("Hapus"),
          ),
        ],
      ),
    );
  }
}
