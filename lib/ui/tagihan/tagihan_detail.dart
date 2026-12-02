import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../helpers/format_helper.dart';
import '../../model/tagihan.dart';
import '../../service/tagihan_service.dart';
import 'tagihan_page.dart';
import 'tagihan_update_form.dart';

class TagihanDetail extends StatefulWidget {
  final Tagihan tagihan;

  const TagihanDetail({super.key, required this.tagihan});

  @override
  State<TagihanDetail> createState() => _TagihanDetailState();
}

class _TagihanDetailState extends State<TagihanDetail> {
  Stream<Tagihan> getData() async* {
    if (widget.tagihan.id != null && !widget.tagihan.id!.startsWith("auto_")) {
      try {
        Tagihan data = await TagihanService().getById(widget.tagihan.id.toString());
        yield data;
      } catch (_) {
        yield widget.tagihan;
      }
    } else {
      yield widget.tagihan;
    }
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
          "Detail Tagihan",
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
          child: StreamBuilder<Tagihan>(
            stream: getData(),
            builder: (context, AsyncSnapshot<Tagihan> snapshot) {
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
                return const Center(child: Text('Data Tagihan Tidak Ditemukan'));
              }

              Tagihan tagihan = snapshot.data!;
              final isLunas = tagihan.isLunasBulanIni;
              final isLewatTempo = tagihan.isLewatTempo;

              final Color headerBg;
              final Color headerIconColor;
              final Color badgeBg;
              final Color badgeText;
              final IconData badgeIcon;
              final String badgeLabel;

              if (isLunas) {
                headerBg = const Color(0xFFDCFCE7);
                headerIconColor = const Color(0xFF15803D);
                badgeBg = const Color(0xFFDCFCE7);
                badgeText = const Color(0xFF15803D);
                badgeIcon = Icons.check_circle_rounded;
                badgeLabel = "LUNAS";
              } else if (isLewatTempo) {
                headerBg = const Color(0xFFFEE2E2);
                headerIconColor = const Color(0xFFDC2626);
                badgeBg = const Color(0xFFFEE2E2);
                badgeText = const Color(0xFFDC2626);
                badgeIcon = Icons.warning_amber_rounded;
                badgeLabel = "LEWAT TEMPO (MENUNGGAK)";
              } else {
                headerBg = const Color(0xFFFEF3C7);
                headerIconColor = const Color(0xFFB45309);
                badgeBg = const Color(0xFFFEF3C7);
                badgeText = const Color(0xFFB45309);
                badgeIcon = Icons.schedule_rounded;
                badgeLabel = "MENUNGGU PEMBAYARAN";
              }

              return ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                children: [
                  // Header Card: Total Tagihan & Status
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
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: headerBg,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Icon(
                              Icons.receipt_long_rounded,
                              color: headerIconColor,
                              size: 32,
                            ),
                          ),
                          const SizedBox(height: 14),

                          Text(
                            FormatHelper.rupiah(tagihan.nominal),
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: textTitle,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 6),

                          Text(
                            "Sewa Kamar ${tagihan.nomorKamar}",
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: primaryTeal,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Status Badge
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                            decoration: BoxDecoration(
                              color: badgeBg,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  badgeIcon,
                                  size: 15,
                                  color: badgeText,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  badgeLabel,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: badgeText,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Tombol Cepat: Toggle Lunas
                          SizedBox(
                            width: double.infinity,
                            height: 44,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isLunas ? const Color(0xFFF1F5F9) : const Color(0xFF15803D),
                                foregroundColor: isLunas ? const Color(0xFF475569) : Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: Icon(isLunas ? Icons.undo_rounded : Icons.check_circle_outline_rounded, size: 18),
                              label: Text(
                                isLunas ? "Batalkan Status Lunas" : "Tandai Sudah Lunas",
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                              onPressed: () => _toggleStatusLunas(tagihan),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Card Informasi Rincian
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
                              Icon(Icons.description_outlined, color: primaryTeal, size: 20),
                              SizedBox(width: 8),
                              Text(
                                "Rincian Tagihan",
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
                            value: tagihan.nomorKamar,
                          ),
                          _barisDetail(
                            icon: Icons.person_outline_rounded,
                            label: "Nama Penyewa",
                            value: tagihan.namaPenghuni,
                          ),
                          _barisDetail(
                            icon: Icons.phone_outlined,
                            label: "Nomor Telepon / WA",
                            value: tagihan.noTelp,
                          ),
                          _barisDetail(
                            icon: Icons.group_outlined,
                            label: "Jumlah Penghuni",
                            value: tagihan.jumlahPenghuni.isNotEmpty ? tagihan.jumlahPenghuni : "1 Orang",
                          ),
                          _barisDetail(
                            icon: Icons.event_outlined,
                            label: "Jatuh Tempo",
                            value: tagihan.tanggalJatuhTempoSiklus,
                          ),
                          if (!isLunas) ...[
                            _barisDetail(
                              icon: Icons.timer_outlined,
                              label: "Toleransi Bayar",
                              value: "5 Hari (s/d ${tagihan.tanggalBatasToleransi})",
                              valueColor: const Color(0xFFD97706),
                            ),
                          ],
                          _barisDetail(
                            icon: Icons.done_all_rounded,
                            label: "Tanggal Bayar",
                            value: tagihan.tanggalBayar.isNotEmpty ? tagihan.tanggalBayar : "Belum Dibayar",
                            valueColor: isLunas ? const Color(0xFF15803D) : textMuted,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Tombol WhatsApp Pengingat
                  SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF16A34A),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.chat_bubble_outline_rounded, size: 20),
                      label: const Text(
                        "Kirim Pengingat Tagihan via WhatsApp",
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      onPressed: () => _showWhatsAppDialog(context, tagihan),
                    ),
                  ),
                  const SizedBox(height: 12),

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
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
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
                                  builder: (context) => TagihanUpdateForm(tagihan: tagihan),
                                ),
                              ).then((_) => setState(() {}));
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFDC2626),
                              side: const BorderSide(color: Color(0xFFDC2626), width: 1.5),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Icons.delete_outline_rounded, size: 18),
                            label: const Text(
                              "Hapus",
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            onPressed: () => _dialogHapus(tagihan),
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

  Future<void> _toggleStatusLunas(Tagihan tagihan) async {
    final isLunas = tagihan.isLunasBulanIni;
    final now = DateTime.now();
    final todayStr = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";

    final updated = Tagihan(
      id: (tagihan.id != null && !tagihan.id!.startsWith("auto_")) ? tagihan.id : null,
      nomorKamar: tagihan.nomorKamar,
      namaPenghuni: tagihan.namaPenghuni,
      noTelp: tagihan.noTelp,
      jumlahPenghuni: tagihan.jumlahPenghuni,
      nominal: tagihan.nominal,
      tanggalJatuhTempo: tagihan.tanggalJatuhTempoSiklus,
      tanggalBayar: isLunas ? "" : todayStr,
      statusTagihan: isLunas ? "Menunggu" : "Lunas",
    );

    if (tagihan.id == null || tagihan.id!.startsWith("auto_")) {
      final saved = await TagihanService().simpan(updated);
      tagihan.id = saved.id;
      tagihan.statusTagihan = saved.statusTagihan;
      tagihan.tanggalBayar = saved.tanggalBayar;
    } else {
      await TagihanService().ubah(updated, tagihan.id.toString());
      tagihan.statusTagihan = updated.statusTagihan;
      tagihan.tanggalBayar = updated.tanggalBayar;
    }
    setState(() {});
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isLunas ? "Status tagihan diubah ke Menunggu" : "Tagihan berhasil ditandai LUNAS!"),
          backgroundColor: isLunas ? const Color(0xFFD97706) : const Color(0xFF15803D),
        ),
      );
    }
  }

  Widget _barisDetail({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    const textTitle = Color(0xFF0F172A);
    const textMuted = Color(0xFF64748B);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: textMuted),
          const SizedBox(width: 12),
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: textMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const Text(" :  ", style: TextStyle(color: textMuted)),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: valueColor ?? textTitle,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showWhatsAppDialog(BuildContext context, Tagihan tagihan) {
    final pesan = "Halo Kak ${tagihan.namaPenghuni}, sekadar mengingatkan sewa kamar ${tagihan.nomorKamar} sebesar ${FormatHelper.rupiah(tagihan.nominal)} dengan jatuh tempo ${tagihan.tanggalJatuhTempo}. Terima kasih 🙏";

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: const [
            Icon(Icons.chat_bubble_outline_rounded, color: Color(0xFF16A34A)),
            SizedBox(width: 8),
            Text(
              "Pengingat Tagihan WA",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Penyewa: ${tagihan.namaPenghuni} (Kamar ${tagihan.nomorKamar})",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            Text("No. WhatsApp: ${tagihan.noTelp}",
                style: const TextStyle(color: Color(0xFF64748B), fontSize: 12)),
            const SizedBox(height: 12),
            const Text(
              "Template Pesan Tagihan:",
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Text(
                pesan,
                style: const TextStyle(fontSize: 12, height: 1.4, color: Color(0xFF1E293B)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Tutup"),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF16A34A),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            icon: const Icon(Icons.copy_rounded, size: 16),
            label: const Text("Salin Pesan"),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: pesan));
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Pesan pengingat tagihan berhasil disalin!"),
                  backgroundColor: Color(0xFF16A34A),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _dialogHapus(Tagihan tagihan) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          "Konfirmasi Hapus",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        content: Text(
          "Yakin ingin menghapus tagihan kamar ${tagihan.nomorKamar} atas nama ${tagihan.namaPenghuni}?",
          style: const TextStyle(fontSize: 13.5, color: Color(0xFF334155)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal", style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              elevation: 0,
            ),
            onPressed: () async {
              if (tagihan.id != null && !tagihan.id!.startsWith("auto_")) {
                await TagihanService().hapus(tagihan);
              }
              if (context.mounted) {
                Navigator.pop(context);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const TagihanPage()),
                );
              }
            },
            child: const Text("Hapus"),
          ),
        ],
      ),
    );
  }
}
