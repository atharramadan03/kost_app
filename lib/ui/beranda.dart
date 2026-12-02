import 'package:flutter/material.dart';
import '../service/kamar_service.dart';
import '../service/penghuni_service.dart';
import '../service/tagihan_service.dart';
import '../widget/app_bottom_nav.dart';
import '../widget/sidebar.dart';
import 'kamar/kamar_page.dart';
import 'penghuni/penghuni_page.dart';
import 'tagihan/tagihan_page.dart';

class Beranda extends StatefulWidget {
  const Beranda({super.key});

  @override
  State<Beranda> createState() => _BerandaState();
}

class _BerandaState extends State<Beranda> {
  int? _totalKamar;
  int? _totalPenghuni;
  int? _totalTagihan;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    try {
      final kamar = await KamarService().listData();
      final penghuni = await PenghuniService().listData();
      final tagihan = await TagihanService().listData();

      if (mounted) {
        setState(() {
          _totalKamar = kamar.length;
          _totalPenghuni = penghuni.length;
          _totalTagihan = tagihan.length;
        });
      }
    } catch (_) {
      // Safe fallback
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
      drawer: const Sidebar(activeRoute: "Beranda"),
      bottomNavigationBar: const AppBottomNav(currentIndex: 0),
      appBar: AppBar(
        backgroundColor: bgSlate,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.menu_rounded, color: textTitle, size: 26),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
            tooltip: "Buka Menu",
          ),
        ),
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: primaryTeal,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.cottage_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: const [
                Text(
                  "KOSTAPP",
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: primaryTeal,
                    letterSpacing: 1.2,
                  ),
                ),
                Text(
                  "Dashboard Kost",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: textTitle,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: CircleAvatar(
              radius: 17,
              backgroundColor: Color(0xFF115E59),
              child: Icon(Icons.person_rounded, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: primaryTeal,
        onRefresh: _loadDashboardData,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                // Hero Greeting Card
                Card(
                  elevation: 0,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: const BorderSide(color: borderOutline),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Text(
                                    "Halo, Admin",
                                    style: TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w800,
                                      color: textTitle,
                                      letterSpacing: -0.3,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE6F4F1),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Text(
                                      "SUPER ADMIN",
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w700,
                                        color: primaryTeal,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                "Kelola operasional kamar, data penyewa, dan transaksi tagihan sewa kost Anda secara terstruktur dalam satu dashboard.",
                                style: TextStyle(
                                  fontSize: 13,
                                  color: textMuted,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE6F4F1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.cottage_rounded,
                            color: primaryTeal,
                            size: 28,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // 3 Quick Stat Cards
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        title: "Kamar",
                        count: _totalKamar,
                        unit: "Unit",
                        icon: Icons.meeting_room_outlined,
                        color: primaryTeal,
                        bgColor: const Color(0xFFE6F4F1),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        title: "Penghuni",
                        count: _totalPenghuni,
                        unit: "Orang",
                        icon: Icons.people_outline_rounded,
                        color: const Color(0xFF16A34A),
                        bgColor: const Color(0xFFDCFCE7),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        title: "Tagihan",
                        count: _totalTagihan,
                        unit: "Data",
                        icon: Icons.receipt_long_rounded,
                        color: const Color(0xFFD97706),
                        bgColor: const Color(0xFFFEF3C7),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Header Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text(
                      "Modul Pengelolaan",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: textTitle,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Card Modul 1: Kamar
                _buildModulCard(
                  title: "Data Kamar",
                  subtitle: "Nomor kamar, tipe fasilitas, harga sewa bulanan, dan status unit.",
                  icon: Icons.door_front_door_outlined,
                  iconColor: primaryTeal,
                  iconBg: const Color(0xFFE6F4F1),
                  badgeText: _totalKamar != null ? "$_totalKamar Unit" : null,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const KamarPage()),
                    );
                  },
                ),

                // Card Modul 2: Penghuni
                _buildModulCard(
                  title: "Data Penghuni",
                  subtitle: "Daftar penyewa aktif, nomor kamar huni, kontak WhatsApp, dan asal kota.",
                  icon: Icons.people_outline_rounded,
                  iconColor: const Color(0xFF16A34A),
                  iconBg: const Color(0xFFDCFCE7),
                  badgeText: _totalPenghuni != null ? "$_totalPenghuni Penyewa" : null,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const PenghuniPage()),
                    );
                  },
                ),

                // Card Modul 3: Tagihan
                _buildModulCard(
                  title: "Data Tagihan",
                  subtitle: "Daftar tagihan sewa bulanan, status lunas / menunggu, dan pengingat WhatsApp.",
                  icon: Icons.receipt_long_rounded,
                  iconColor: const Color(0xFFD97706),
                  iconBg: const Color(0xFFFEF3C7),
                  badgeText: _totalTagihan != null ? "$_totalTagihan Tagihan" : null,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const TagihanPage()),
                    ).then((_) => _loadDashboardData());
                  },
                ),

                const SizedBox(height: 20),

                // Info Sinkronisasi Server
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderOutline),
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.cloud_done_outlined, size: 20, color: Color(0xFF16A34A)),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          "Data tersinkronisasi otomatis secara realtime dengan REST API MockAPI.",
                          style: TextStyle(
                            fontSize: 12,
                            color: textMuted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required int? count,
    required String unit,
    required IconData icon,
    required Color color,
    required Color bgColor,
  }) {
    const borderOutline = Color(0xFFE2E8F0);
    const textTitle = Color(0xFF0F172A);
    const textMuted = Color(0xFF64748B);

    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: borderOutline),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 18),
                ),
                Text(
                  unit,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              count != null ? count.toString() : "...",
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: textTitle,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModulCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required VoidCallback onTap,
    String? badgeText,
  }) {
    const borderOutline = Color(0xFFE2E8F0);
    const textTitle = Color(0xFF0F172A);
    const textMuted = Color(0xFF64748B);

    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: borderOutline),
      ),
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: iconColor, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: textTitle,
                          ),
                        ),
                        if (badgeText != null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              badgeText,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: textMuted,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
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
              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF94A3B8),
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
