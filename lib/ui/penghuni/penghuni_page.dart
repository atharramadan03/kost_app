import 'package:flutter/material.dart';
import '../../model/penghuni.dart';
import '../../service/penghuni_service.dart';
import '../../widget/app_bottom_nav.dart';
import '../../widget/sidebar.dart';
import 'penghuni_form.dart';
import 'penghuni_item.dart';

class PenghuniPage extends StatefulWidget {
  const PenghuniPage({super.key});

  @override
  State<PenghuniPage> createState() => _PenghuniPageState();
}

class _PenghuniPageState extends State<PenghuniPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = "";

  Stream<List<Penghuni>> getList() async* {
    List<Penghuni> data = await PenghuniService().listData();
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
      drawer: const Sidebar(activeRoute: "Data Penghuni"),
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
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
          "Data Penghuni",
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
        icon: const Icon(Icons.person_add_rounded, size: 22),
        label: const Text(
          "Penghuni Baru",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const PenghuniForm()),
          ).then((_) => _refresh());
        },
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: StreamBuilder<List<Penghuni>>(
            stream: getList(),
            builder: (context, AsyncSnapshot<List<Penghuni>> snapshot) {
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

              final filteredData = allData.where((p) {
                if (_searchQuery.isEmpty) return true;
                final q = _searchQuery.toLowerCase();
                return p.namaPenghuni.toLowerCase().contains(q) ||
                    p.nomorKamar.toLowerCase().contains(q) ||
                    p.asalKota.toLowerCase().contains(q) ||
                    p.nik.toLowerCase().contains(q);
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
                          hintText: "Cari nama, kamar, atau asal kota...",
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
                    const SizedBox(height: 14),

                    // List Item Penghuni atau Empty State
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
                                Icons.people_outline_rounded,
                                size: 32,
                                color: Color(0xFF94A3B8),
                              ),
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              "Tidak ada data penghuni",
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: textTitle,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              "Coba cari dengan kata kunci lain atau tambahkan penyewa baru.",
                              style: TextStyle(fontSize: 12, color: textMuted),
                            ),
                          ],
                        ),
                      )
                    else
                      ...filteredData.map((penghuni) => PenghuniItem(
                            penghuni: penghuni,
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
}
