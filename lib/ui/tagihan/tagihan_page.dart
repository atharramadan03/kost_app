import 'package:flutter/material.dart';
import '../../model/kamar.dart';
import '../../model/penghuni.dart';
import '../../model/tagihan.dart';
import '../../service/kamar_service.dart';
import '../../service/penghuni_service.dart';
import '../../service/tagihan_service.dart';
import '../../widget/app_bottom_nav.dart';
import '../../widget/sidebar.dart';
import 'tagihan_item.dart';

class TagihanPage extends StatefulWidget {
  const TagihanPage({super.key});

  @override
  State<TagihanPage> createState() => _TagihanPageState();
}

class _TagihanPageState extends State<TagihanPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _selectedFilter = "Semua";
  String _searchQuery = "";

  Stream<List<Tagihan>> getList() async* {
    try {
      // 1. Ambil data tagihan resmi yang sudah tersimpan di MockAPI
      List<Tagihan> existingTagihan = await TagihanService().listData();

      // 2. Ambil data penghuni dan kamar untuk mendeteksi kamar terisi secara otomatis
      List<Penghuni> penghuniList = [];
      List<Kamar> kamarList = [];
      try {
        penghuniList = await PenghuniService().listData();
      } catch (_) {}
      try {
        kamarList = await KamarService().listData();
      } catch (_) {}

      final kamarMap = {for (var k in kamarList) k.nomorKamar.trim().toLowerCase(): k};
      final tagihanMap = {for (var t in existingTagihan) t.nomorKamar.trim().toLowerCase(): t};

      List<Tagihan> combined = [];

      // Loop semua penghuni yang menempati kamar kost
      for (var p in penghuniList) {
        final roomKey = p.nomorKamar.trim().toLowerCase();
        if (roomKey.isEmpty) continue;

        if (tagihanMap.containsKey(roomKey)) {
          // Sudah ada data tagihan resmi di database MockAPI
          combined.add(tagihanMap[roomKey]!);
          tagihanMap.remove(roomKey); // ditandai sudah diambil
        } else {
          // Kamar terisi tapi belum ada tagihan manual -> Otomatis buat tagihan sewa
          final kamar = kamarMap[roomKey];
          var basePrice = 800000;
          if (kamar != null && kamar.hargaBulanan.isNotEmpty) {
            basePrice = int.tryParse(kamar.hargaBulanan.replaceAll(RegExp(r'[^0-9]'), '')) ?? 800000;
          }

          int occupantCount = 1;
          if (p.asalKota.contains("4 Orang")) {
            occupantCount = 4;
          } else if (p.asalKota.contains("3 Orang")) {
            occupantCount = 3;
          } else if (p.asalKota.contains("2 Orang")) {
            occupantCount = 2;
          }

          final extraFee = (occupantCount > 1) ? (occupantCount - 1) * 200000 : 0;
          final totalNominal = (basePrice + extraFee).toString();

          final now = DateTime.now();
          final jatuhTempoStr = "${now.year}-${now.month.toString().padLeft(2, '0')}-10";

          combined.add(
            Tagihan(
              id: "auto_${p.nomorKamar}",
              nomorKamar: p.nomorKamar,
              namaPenghuni: p.namaPenghuni,
              noTelp: p.noTelp,
              jumlahPenghuni: "$occupantCount Orang",
              nominal: totalNominal,
              tanggalJatuhTempo: jatuhTempoStr,
              tanggalBayar: "",
              statusTagihan: "Menunggu",
            ),
          );
        }
      }

      // Masukkan juga tagihan manual lain yang tersisa di MockAPI
      combined.addAll(tagihanMap.values);

      yield combined;
    } catch (_) {
      // Fallback jika API kamar/penghuni mengalami kendala koneksi
      List<Tagihan> fallback = await TagihanService().listData();
      yield fallback;
    }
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
      drawer: const Sidebar(activeRoute: "Data Tagihan"),
      bottomNavigationBar: const AppBottomNav(currentIndex: 3),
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
          "Data Tagihan Sewa",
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
          constraints: const BoxConstraints(maxWidth: 760),
          child: StreamBuilder<List<Tagihan>>(
            stream: getList(),
            builder: (context, AsyncSnapshot<List<Tagihan>> snapshot) {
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
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return RefreshIndicator(
                  color: primaryTeal,
                  onRefresh: () async => _refresh(),
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                    children: [
                      _buildHeaderBanner(),
                      const SizedBox(height: 50),
                      Center(
                        child: Column(
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE6F4F1),
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: const Icon(
                                Icons.receipt_long_rounded,
                                color: primaryTeal,
                                size: 40,
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              "Tidak Ada Tagihan Aktif",
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: textTitle,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              "Tagihan sewa muncul otomatis saat ada kamar terisi. Daftarkan penyewa di menu Data Penghuni.",
                              style: TextStyle(fontSize: 13, color: textMuted),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }

              final allData = snapshot.data!;

              // Filter logic
              List<Tagihan> filtered = allData.where((t) {
                final matchQuery = t.nomorKamar.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                    t.namaPenghuni.toLowerCase().contains(_searchQuery.toLowerCase());
                if (!matchQuery) return false;

                final isLunas = t.isLunasBulanIni;
                final isLewat = t.isLewatTempo;

                if (_selectedFilter == "Lunas") {
                  return isLunas;
                } else if (_selectedFilter == "Menunggu") {
                  return !isLunas && !isLewat;
                } else if (_selectedFilter == "Lewat Tempo") {
                  return isLewat;
                }
                return true;
              }).toList();

              return RefreshIndicator(
                color: primaryTeal,
                onRefresh: () async => _refresh(),
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  children: [
                    // Header Banner Summary
                    _buildHeaderBanner(),
                    const SizedBox(height: 16),

                    // Search Bar
                    TextField(
                      controller: _searchCtrl,
                      onChanged: (val) => setState(() => _searchQuery = val.trim()),
                      decoration: InputDecoration(
                        hintText: "Cari nomor kamar atau nama penyewa...",
                        hintStyle: const TextStyle(color: textMuted, fontSize: 13.5),
                        prefixIcon: const Icon(Icons.search_rounded, color: textMuted),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded, size: 18),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() => _searchQuery = "");
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: borderOutline),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: borderOutline),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: primaryTeal, width: 1.8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Filter Chips: Semua, Lunas, Menunggu, Lewat Tempo
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _filterChip("Semua"),
                          const SizedBox(width: 8),
                          _filterChip("Lunas"),
                          const SizedBox(width: 8),
                          _filterChip("Menunggu"),
                          const SizedBox(width: 8),
                          _filterChip("Lewat Tempo"),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // List Tagihan
                    if (filtered.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        child: Center(
                          child: Text(
                            "Tidak ada tagihan yang cocok dengan filter",
                            style: const TextStyle(fontSize: 13, color: textMuted),
                          ),
                        ),
                      )
                    else
                      ...filtered.map(
                        (tagihan) => TagihanItem(
                          tagihan: tagihan,
                          onKembali: _refresh,
                        ),
                      ),
                    const SizedBox(height: 80),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderBanner() {
    const primaryTeal = Color(0xFF0F766E);
    const borderOutline = Color(0xFFE2E8F0);
    const textTitle = Color(0xFF0F172A);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderOutline),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFE6F4F1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.receipt_long_rounded,
              color: primaryTeal,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  "Kelola Tagihan Sewa",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: textTitle,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  "Pantau jatuh tempo dan status pembayaran sewa kamar kost.",
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label) {
    const primaryTeal = Color(0xFF0F766E);
    const borderOutline = Color(0xFFE2E8F0);
    final isSelected = _selectedFilter == label;

    return InkWell(
      onTap: () => setState(() => _selectedFilter = label),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? primaryTeal : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? primaryTeal : borderOutline,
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
