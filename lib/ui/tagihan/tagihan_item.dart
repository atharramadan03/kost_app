import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../helpers/format_helper.dart';
import '../../model/tagihan.dart';
import 'tagihan_detail.dart';

class TagihanItem extends StatelessWidget {
  final Tagihan tagihan;
  final VoidCallback? onKembali;

  const TagihanItem({super.key, required this.tagihan, this.onKembali});

  @override
  Widget build(BuildContext context) {
    const primaryTeal = Color(0xFF0F766E);
    const borderOutline = Color(0xFFE2E8F0);
    const textTitle = Color(0xFF0F172A);
    const textMuted = Color(0xFF64748B);

    final isLunas = tagihan.isLunasBulanIni;
    final isLewatTempo = tagihan.isLewatTempo;

    final Color badgeBg;
    final Color badgeText;
    final IconData badgeIcon;
    final String badgeLabel;

    if (isLunas) {
      badgeBg = const Color(0xFFDCFCE7);
      badgeText = const Color(0xFF15803D);
      badgeIcon = Icons.check_circle_rounded;
      badgeLabel = "LUNAS";
    } else if (isLewatTempo) {
      badgeBg = const Color(0xFFFEE2E2);
      badgeText = const Color(0xFFDC2626);
      badgeIcon = Icons.warning_amber_rounded;
      badgeLabel = "LEWAT TEMPO";
    } else {
      badgeBg = const Color(0xFFFEF3C7);
      badgeText = const Color(0xFFB45309);
      badgeIcon = Icons.schedule_rounded;
      badgeLabel = "MENUNGGU";
    }

    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: borderOutline),
      ),
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => TagihanDetail(tagihan: tagihan),
            ),
          ).then((_) => onKembali?.call());
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar: Room Badge & Status Badge
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE6F4F1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.meeting_room_outlined, size: 13, color: primaryTeal),
                        const SizedBox(width: 5),
                        Text(
                          "Kamar ${tagihan.nomorKamar}",
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: primaryTeal,
                          ),
                        ),
                        if (tagihan.jumlahPenghuni.isNotEmpty) ...[
                          const SizedBox(width: 4),
                          Text(
                            "• ${tagihan.jumlahPenghuni}",
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: Color(0xFF475569),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Status Tagihan Pill
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3.5),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          badgeIcon,
                          size: 13,
                          color: badgeText,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          badgeLabel,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: badgeText,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Middle: Nama Penghuni & Aksi WA
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tagihan.namaPenghuni,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: textTitle,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.calendar_month_outlined, size: 13, color: textMuted),
                            const SizedBox(width: 4),
                            Text(
                              "Batas: ${tagihan.tanggalJatuhTempoSiklus}",
                              style: const TextStyle(
                                fontSize: 12,
                                color: textMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          FormatHelper.rupiah(tagihan.nominal),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: primaryTeal,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // WhatsApp Action Button
                  InkWell(
                    onTap: () => _showWhatsAppDialog(context),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF86EFAC)),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.chat_bubble_outline_rounded, color: Color(0xFF16A34A), size: 20),
                          SizedBox(height: 2),
                          Text(
                            "Tagih WA",
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF16A34A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showWhatsAppDialog(BuildContext context) {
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
}
