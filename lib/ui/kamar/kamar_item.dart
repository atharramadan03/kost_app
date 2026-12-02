import 'package:flutter/material.dart';
import '../../helpers/format_helper.dart';
import '../../model/kamar.dart';
import 'kamar_detail.dart';

class KamarItem extends StatelessWidget {
  final Kamar kamar;
  final VoidCallback? onKembali;

  const KamarItem({super.key, required this.kamar, this.onKembali});

  @override
  Widget build(BuildContext context) {
    const primaryTeal = Color(0xFF0F766E);
    const borderOutline = Color(0xFFE2E8F0);
    const textTitle = Color(0xFF0F172A);
    const textMuted = Color(0xFF64748B);

    final bool isTersedia = kamar.statusKamar.trim().toLowerCase() == "tersedia";

    final badgeBg = isTersedia ? const Color(0xFFDCFCE7) : const Color(0xFFFEF3C7);
    final badgeText = isTersedia ? const Color(0xFF166534) : const Color(0xFF92400E);
    final iconBg = isTersedia ? const Color(0xFFE6F4F1) : const Color(0xFFF1F5F9);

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
            MaterialPageRoute(builder: (context) => KamarDetail(kamar: kamar)),
          ).then((_) => onKembali?.call());
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Icon Box Sesuai Stitch
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.bedroom_parent_outlined,
                  color: isTersedia ? primaryTeal : const Color(0xFF475569),
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),

              // Info Unit & Harga
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Kamar ${kamar.nomorKamar}",
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: textTitle,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      "${kamar.tipeKamar} • ${FormatHelper.rupiah(kamar.hargaBulanan)}/bln",
                      style: const TextStyle(
                        fontSize: 12,
                        color: textMuted,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Status Chip Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  kamar.statusKamar.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: badgeText,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF94A3B8),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
