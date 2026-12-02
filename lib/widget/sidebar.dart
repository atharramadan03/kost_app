import 'package:flutter/material.dart';
import '../helpers/user_info.dart';
import '../ui/beranda.dart';
import '../ui/kamar/kamar_page.dart';
import '../ui/login.dart';
import '../ui/penghuni/penghuni_page.dart';
import '../ui/tagihan/tagihan_page.dart';

class Sidebar extends StatelessWidget {
  final String activeRoute;
  const Sidebar({super.key, this.activeRoute = "Beranda"});

  @override
  Widget build(BuildContext context) {
    const primaryTeal = Color(0xFF0F766E);
    const bgSlate = Color(0xFFF8FAFC);
    const borderOutline = Color(0xFFE2E8F0);
    const textTitle = Color(0xFF0F172A);

    return Drawer(
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          // Header Teal Sesuai Referensi Stitch
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 48, 16, 24),
            decoration: const BoxDecoration(
              color: primaryTeal,
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(24),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Avatar dengan Online Indicator Hijau
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            color: const Color(0xFF115E59),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(
                            Icons.person_rounded,
                            size: 36,
                            color: Colors.white,
                          ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              color: const Color(0xFF16A34A),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2.5),
                            ),
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                      tooltip: "Tutup Menu",
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Text(
                      "Admin",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF115E59),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        "SUPER ADMIN",
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFCCFBF1),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  "admin@admin.com",
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFFCCFBF1),
                  ),
                ),
              ],
            ),
          ),

          // Menu List (Clean tanpa badge angka 1)
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              children: [
                _buildMenuItem(
                  title: "Beranda",
                  icon: Icons.cottage_outlined,
                  isActive: activeRoute == "Beranda",
                  onTap: () {
                    Navigator.pop(context);
                    if (activeRoute != "Beranda") {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => const Beranda()),
                      );
                    }
                  },
                ),
                _buildMenuItem(
                  title: "Data Kamar",
                  icon: Icons.meeting_room_outlined,
                  isActive: activeRoute == "Data Kamar",
                  onTap: () {
                    Navigator.pop(context);
                    if (activeRoute != "Data Kamar") {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => const KamarPage()),
                      );
                    }
                  },
                ),
                _buildMenuItem(
                  title: "Data Penghuni",
                  icon: Icons.people_outline_rounded,
                  isActive: activeRoute == "Data Penghuni",
                  onTap: () {
                    Navigator.pop(context);
                    if (activeRoute != "Data Penghuni") {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => const PenghuniPage()),
                      );
                    }
                  },
                ),
                _buildMenuItem(
                  title: "Data Tagihan",
                  icon: Icons.receipt_long_rounded,
                  isActive: activeRoute == "Data Tagihan",
                  onTap: () {
                    Navigator.pop(context);
                    if (activeRoute != "Data Tagihan") {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => const TagihanPage()),
                      );
                    }
                  },
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Divider(color: borderOutline),
                ),
                _buildLogoutItem(context),
              ],
            ),
          ),

          // Drawer Bottom Info Container
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: const BoxDecoration(
              color: bgSlate,
              border: Border(
                top: BorderSide(color: borderOutline),
              ),
              borderRadius: BorderRadius.only(
                bottomRight: Radius.circular(24),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      "KostApp Mobile",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: textTitle,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      "Versi 2.4.0 (Flutter Build)",
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
                const Icon(
                  Icons.apartment_rounded,
                  color: primaryTeal,
                  size: 26,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required String title,
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    const primaryTeal = Color(0xFF0F766E);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      child: Material(
        color: isActive ? const Color(0xFFE6F4F1) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          leading: Icon(
            icon,
            color: isActive ? primaryTeal : const Color(0xFF475569),
            size: 22,
          ),
          title: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              color: isActive ? primaryTeal : const Color(0xFF1E293B),
            ),
          ),
          trailing: isActive
              ? Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: primaryTeal,
                    shape: BoxShape.circle,
                  ),
                )
              : null,
          onTap: onTap,
        ),
      ),
    );
  }

  Widget _buildLogoutItem(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      child: ListTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        leading: const Icon(
          Icons.logout_rounded,
          color: Color(0xFFDC2626),
          size: 22,
        ),
        title: const Text(
          "Keluar",
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFFDC2626),
          ),
        ),
        onTap: () {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Text(
                "Konfirmasi Keluar",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              content: const Text("Apakah Anda yakin ingin keluar dari akun admin?"),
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
                    await UserInfo().logout();
                    if (!context.mounted) return;
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (context) => const Login()),
                      (Route<dynamic> route) => false,
                    );
                  },
                  child: const Text("Keluar"),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
