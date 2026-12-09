import 'package:flutter/material.dart';
import '../../model/kamar.dart';
import '../../service/kamar_service.dart';
import '../../widget/app_bottom_nav.dart';
import '../../widget/sidebar.dart';
import 'kamar_form.dart';
import 'kamar_item.dart';

class KamarPage extends StatefulWidget {
  const KamarPage({super.key});

  @override
  State<KamarPage> createState() => _KamarPageState();
}

class _KamarPageState extends State<KamarPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _selectedFilter = "Semua"; // "Semua", "Tersedia", "Terisi"
  String _searchQuery = "";

  Stream<List<Kamar>> getList() async* {
    List<Kamar> data = await KamarService().listData();
    yield data;
  }

  void _refresh() {
    setState(() {});
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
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
      drawer: const Sidebar(activeRoute: "Data Kamar"),
      bottomNavigationBar: const AppBottomNav(currentIndex: 1),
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
        title: const Text(
          "Data Kamar",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: textTitle,
          ),
        ),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: primaryTeal,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        icon: const Icon(Icons.add_rounded, size: 22),
        label: const Text(
          "Kamar Baru",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const KamarForm()),
          ).then((_) => _refresh());
        },
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: StreamBuilder<List<Kamar>>(
            stream: getList(),
            builder: (context, AsyncSnapshot<List<Kamar>> snapshot) {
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

              final allData = snapshot.data ?? [];

              // Filter berdasarkan Chip dan Pencarian
              final filteredData = allData.where((k) {
                final matchFilter = _selectedFilter == "Semua" ||
                    k.statusKamar.trim().toLowerCase() == _selectedFilter.toLowerCase();
                final matchSearch = _searchQuery.isEmpty ||
                    k.nomorKamar.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                    k.tipeKamar.toLowerCase().contains(_searchQuery.toLowerCase());
                return matchFilter && matchSearch;
              }).toList();

              return RefreshIndicator(
                color: primaryTeal,
                onRefresh: () async => _refresh(),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                  children: [
                    // Search Bar Sesuai Stitch
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: borderOutline),
                      ),
                      child: TextField(
                        controller: _searchCtrl,
                        onChanged: (val) {
                          setState(() {
                            _searchQuery = val.trim();
                          });
                        },
                        decoration: InputDecoration(
                          hintText: "Cari nomor atau tipe kamar...",
                          hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
                          prefixIcon: const Icon(Icons.search_rounded, color: textMuted, size: 22),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear_rounded, color: textMuted, size: 18),
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    setState(() {
                                      _searchQuery = "";
                                    });
                                  },
                                )
                              : null,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Filter Chips Row
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildFilterChip("Semua", primaryTeal),
                          const SizedBox(width: 8),
                          _buildFilterChip("Tersedia", primaryTeal),
                          const SizedBox(width: 8),
                          _buildFilterChip("Terisi", primaryTeal),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // List Item Kamar atau Empty State
                    if (filteredData.isEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 48),
                        alignment: Alignment.center,
                        child: Column(
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: const Icon(
                                Icons.door_front_door_outlined,
                                size: 32,
                                color: Color(0xFF94A3B8),
                              ),
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              "Tidak ada data kamar",
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: textTitle,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              "Coba ubah kata kunci pencarian atau filter status.",
                              style: TextStyle(fontSize: 12, color: textMuted),
                            ),
                          ],
                        ),
                      )
                    else
                      ...filteredData.map((kamar) => KamarItem(
                            kamar: kamar,
                            onKembali: _refresh,
                          )),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, Color primaryTeal) {
    final bool isSelected = _selectedFilter == label;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedFilter = label;
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? primaryTeal : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? primaryTeal : const Color(0xFFE2E8F0),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            color: isSelected ? Colors.white : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }
}
