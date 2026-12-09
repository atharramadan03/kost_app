import 'package:flutter/material.dart';
import '../../helpers/format_helper.dart';
import '../../model/kamar.dart';
import '../../model/penghuni.dart';
import '../../service/kamar_service.dart';
import '../../service/penghuni_service.dart';
import 'kamar_page.dart';
import 'kamar_update_form.dart';

class KamarDetail extends StatefulWidget {
  final Kamar kamar;

  const KamarDetail({super.key, required this.kamar});

  @override
  State<KamarDetail> createState() => _KamarDetailState();
}

class _KamarDetailState extends State<KamarDetail> {
  Stream<Kamar> getData() async* {
    Kamar data = await KamarService().getById(widget.kamar.id.toString());
    yield data;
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
          "Detail Kamar",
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
          child: StreamBuilder<Kamar>(
            stream: getData(),
            builder: (context, AsyncSnapshot<Kamar> snapshot) {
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
                return const Center(child: Text('Data Kamar Tidak Ditemukan'));
              }

              Kamar kamar = snapshot.data!;
              final bool isTersedia = kamar.statusKamar.trim().toLowerCase() == "tersedia";
              final badgeBg = isTersedia ? const Color(0xFFDCFCE7) : const Color(0xFFFEF3C7);
              final badgeText = isTersedia ? const Color(0xFF166534) : const Color(0xFF92400E);

              return ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                children: [
                  // Header Hero Banner Card Sesuai Stitch
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0F766E), Color(0xFF115E59)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x1A0F766E),
                          blurRadius: 16,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0x2EFFFFFF),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.meeting_room_outlined, size: 14, color: Colors.white),
                                  SizedBox(width: 6),
                                  Text(
                                    "Unit Hunian Kost",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: isTersedia ? const Color(0xFFDCFCE7) : const Color(0xFFFEF3C7),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                kamar.statusKamar.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: badgeText,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          "NOMOR KAMAR",
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF99F6E4),
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Kamar ${kamar.nomorKamar}",
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Divider(color: Color(0x33FFFFFF)),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Biaya Sewa Bulanan",
                              style: TextStyle(fontSize: 13, color: Color(0xFFCCFBF1)),
                            ),
                            Text(
                              "${FormatHelper.rupiah(kamar.hargaBulanan)} / bln",
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Informasi Spesifikasi Unit Card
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
                              Icon(Icons.info_outline_rounded, color: primaryTeal, size: 20),
                              SizedBox(width: 8),
                              Text(
                                "Informasi Spesifikasi Kamar",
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
                            icon: Icons.tag_rounded,
                            label: "Nomor Kamar",
                            value: kamar.nomorKamar,
                          ),
                          _barisDetail(
                            icon: Icons.king_bed_outlined,
                            label: "Tipe Kamar",
                            value: kamar.tipeKamar.contains("•")
                                ? kamar.tipeKamar.split("•")[0].trim()
                                : kamar.tipeKamar,
                          ),
                          _barisDetail(
                            icon: Icons.group_outlined,
                            label: "Batas Maksimal",
                            value: kamar.tipeKamar.contains("•")
                                ? kamar.tipeKamar.split("•")[1].trim()
                                : (kamar.tipeKamar.toLowerCase().contains("deluxe") || kamar.tipeKamar.toLowerCase().contains("tipe")
                                    ? "Maks. 2 Orang"
                                    : "Maks. 1 Orang"),
                          ),
                          _barisDetail(
                            icon: Icons.payments_outlined,
                            label: "Harga Bulanan",
                            value: FormatHelper.rupiah(kamar.hargaBulanan),
                            valueColor: primaryTeal,
                            isBold: true,
                          ),
                          _barisDetail(
                            icon: Icons.check_circle_outline_rounded,
                            label: "Status Ketersediaan",
                            value: kamar.statusKamar,
                            badgeColor: badgeBg,
                            badgeTextColor: badgeText,
                          ),
                          _buildFasilitasTermasuk(kamar),
                          _buildPenghuniInfo(kamar),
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
                                  builder: (context) => KamarUpdateForm(kamar: kamar),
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
                            onPressed: () => _konfirmasiHapus(context, kamar),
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
    Color? badgeColor,
    Color? badgeTextColor,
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
            child: badgeColor != null
                ? Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: badgeColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        value,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: badgeTextColor ?? textTitle,
                        ),
                      ),
                    ),
                  )
                : Text(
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

  Widget _buildFasilitasTermasuk(Kamar kamar) {
    const textTitle = Color(0xFF0F172A);
    const borderOutline = Color(0xFFE2E8F0);
    final tp = kamar.tipeKamar.trim().toLowerCase();

    final List<Map<String, dynamic>> items;
    if (tp.contains("standar") || tp.contains("kipas")) {
      items = [
        {"icon": Icons.shower_outlined, "nama": "Kamar Mandi Luar"},
        {"icon": Icons.air_rounded, "nama": "Kipas Angin"},
        {"icon": Icons.bed_rounded, "nama": "Kasur Single"},
        {"icon": Icons.inventory_2_outlined, "nama": "Lemari Pakaian"},
        {"icon": Icons.wifi_rounded, "nama": "WiFi High Speed"},
        {"icon": Icons.bolt_rounded, "nama": "Listrik Token"},
      ];
    } else if (tp.contains("tipe b")) {
      items = [
        {"icon": Icons.shower_outlined, "nama": "Kamar Mandi Luar"},
        {"icon": Icons.ac_unit_rounded, "nama": "AC Dingin"},
        {"icon": Icons.bed_rounded, "nama": "Kasur Single"},
        {"icon": Icons.inventory_2_outlined, "nama": "Lemari Pakaian"},
        {"icon": Icons.desk_outlined, "nama": "Meja Belajar"},
        {"icon": Icons.wifi_rounded, "nama": "WiFi High Speed"},
        {"icon": Icons.bolt_rounded, "nama": "Listrik Token"},
      ];
    } else if (tp.contains("tipe a")) {
      items = [
        {"icon": Icons.shower_rounded, "nama": "Kamar Mandi Dalam"},
        {"icon": Icons.ac_unit_rounded, "nama": "AC Dingin"},
        {"icon": Icons.bed_rounded, "nama": "Kasur Springbed"},
        {"icon": Icons.inventory_2_outlined, "nama": "Lemari Pakaian"},
        {"icon": Icons.desk_outlined, "nama": "Meja Belajar"},
        {"icon": Icons.wifi_rounded, "nama": "WiFi High Speed"},
        {"icon": Icons.bolt_rounded, "nama": "Listrik Token"},
      ];
    } else {
      // Deluxe / default
      items = [
        {"icon": Icons.shower_rounded, "nama": "Kamar Mandi Dalam"},
        {"icon": Icons.hot_tub_rounded, "nama": "Water Heater"},
        {"icon": Icons.ac_unit_rounded, "nama": "AC Dingin"},
        {"icon": Icons.bed_rounded, "nama": "Kasur Queen Springbed"},
        {"icon": Icons.inventory_2_outlined, "nama": "Lemari 2 Pintu"},
        {"icon": Icons.desk_outlined, "nama": "Meja Kerja"},
        {"icon": Icons.wifi_rounded, "nama": "WiFi High Speed"},
        {"icon": Icons.bolt_rounded, "nama": "Listrik Token"},
      ];
    }

    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderOutline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Icon(Icons.inventory_2_outlined, color: Color(0xFF0F766E), size: 18),
                  SizedBox(width: 8),
                  Text(
                    "Fasilitas Termasuk",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: textTitle,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: borderOutline),
                ),
                child: Text(
                  "${items.length} Item",
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: items.map((f) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFDBEAFE)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(f["icon"] as IconData, size: 15, color: const Color(0xFF0F766E)),
                    const SizedBox(width: 6),
                    Text(
                      f["nama"] as String,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPenghuniInfo(Kamar kamar) {
    if (kamar.statusKamar.trim().toLowerCase() != 'terisi') {
      return const SizedBox.shrink();
    }
    return FutureBuilder<List<Penghuni>>(
      future: PenghuniService().listData(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox.shrink();
        }
        final matches = snapshot.data!.where(
          (p) => p.nomorKamar.trim().toLowerCase() == kamar.nomorKamar.trim().toLowerCase(),
        );
        if (matches.isEmpty) {
          return const SizedBox.shrink();
        }
        final penghuni = matches.first;

        return Container(
          margin: const EdgeInsets.only(top: 14),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF0FDF4),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFBBF7D0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: const [
                  Icon(Icons.person_pin_rounded, color: Color(0xFF16A34A), size: 18),
                  SizedBox(width: 8),
                  Text(
                    "Penghuni Kamar Saat Ini",
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF166534),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          penghuni.namaPenghuni,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Domisili: ${penghuni.asalKota}",
                          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFF86EFAC)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.phone_outlined, size: 14, color: Color(0xFF16A34A)),
                        const SizedBox(width: 5),
                        Text(
                          penghuni.noTelp,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF166534),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _konfirmasiHapus(BuildContext context, Kamar kamar) {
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
        content: Text("Apakah Anda yakin ingin menghapus data Kamar ${kamar.nomorKamar}?"),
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
              await KamarService().hapus(kamar);
              if (!mounted) return;
              nav.pushReplacement(
                MaterialPageRoute(builder: (context) => const KamarPage()),
              );
            },
            child: const Text("Hapus"),
          ),
        ],
      ),
    );
  }
}
