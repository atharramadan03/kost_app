class Tagihan {
  String? id;
  String nomorKamar;
  String namaPenghuni;
  String noTelp;
  String jumlahPenghuni;
  String nominal;
  String tanggalJatuhTempo;
  String tanggalBayar;
  String statusTagihan;

  Tagihan({
    this.id,
    required this.nomorKamar,
    required this.namaPenghuni,
    required this.noTelp,
    required this.jumlahPenghuni,
    required this.nominal,
    required this.tanggalJatuhTempo,
    required this.tanggalBayar,
    required this.statusTagihan,
  });

  factory Tagihan.fromJson(Map<String, dynamic> json) => Tagihan(
        id: json["id"]?.toString(),
        nomorKamar: (json["nomor_kamar"] ?? "").toString(),
        namaPenghuni: (json["nama_penghuni"] ?? "").toString(),
        noTelp: (json["no_telp"] ?? "").toString(),
        jumlahPenghuni: (json["jumlah_penghuni"] ?? "").toString(),
        nominal: (json["nominal"] ?? "").toString(),
        tanggalJatuhTempo: (json["tanggal_jatuh_tempo"] ?? "").toString(),
        tanggalBayar: (json["tanggal_bayar"] ?? "").toString(),
        statusTagihan: (json["status_tagihan"] ?? "").toString(),
      );

  Map<String, dynamic> toJson() => {
        "nomor_kamar": nomorKamar,
        "nama_penghuni": namaPenghuni,
        "no_telp": noTelp,
        "jumlah_penghuni": jumlahPenghuni,
        "nominal": nominal,
        "tanggal_jatuh_tempo": tanggalJatuhTempo,
        "tanggal_bayar": tanggalBayar,
        "status_tagihan": statusTagihan,
      };

  /// Cek apakah pembayaran tagihan ini mencakup bulan berjalan saat ini.
  /// Jika tagihan ditandai 'Lunas' tetapi tanggal bayar / jatuh tempo berada di bulan lampau,
  /// maka untuk bulan berjalan statusnya belum lunas (bergulir ke siklus bulan baru).
  bool get isLunasBulanIni {
    if (statusTagihan.trim().toLowerCase() != "lunas") return false;

    DateTime? tglAcuan = DateTime.tryParse(tanggalBayar.trim());
    tglAcuan ??= DateTime.tryParse(tanggalJatuhTempo.trim());

    if (tglAcuan == null) return true;

    final now = DateTime.now();
    if (tglAcuan.year > now.year) return true;
    if (tglAcuan.year == now.year && tglAcuan.month >= now.month) return true;

    return false;
  }

  /// Batas masa toleransi pembayaran sewa kost (5 hari)
  static const int hariToleransi = 5;

  /// Cek apakah tagihan saat ini sudah melewati batas toleransi 5 hari
  bool get isLewatTempo {
    if (isLunasBulanIni) return false;

    if (statusTagihan.trim().toLowerCase().contains("lewat") ||
        statusTagihan.trim().toLowerCase().contains("tempo")) {
      return true;
    }

    DateTime? due = DateTime.tryParse(tanggalJatuhTempo.trim());
    if (due == null) return false;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Jika tagihan belum lunas dan jatuh temponya berada di bulan lampau
    if (due.year < now.year || (due.year == now.year && due.month < now.month)) {
      return true;
    }

    DateTime effectiveDue = DateTime(due.year, due.month, due.day);
    // Toleransi 5 hari: Jatuh tempo tgl 1 -> toleransi s/d tgl 5 -> menunggak mulai tgl 6
    final batasToleransi = DateTime(effectiveDue.year, effectiveDue.month, effectiveDue.day + (hariToleransi - 1));
    return today.isAfter(batasToleransi);
  }

  /// Cek apakah saat ini berada dalam masa toleransi (jatuh tempo s/d toleransi 5 hari)
  bool get isMasaToleransi {
    if (isLunasBulanIni || isLewatTempo) return false;

    DateTime? due = DateTime.tryParse(tanggalJatuhTempo.trim());
    if (due == null) return false;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    if (due.year < now.year || (due.year == now.year && due.month < now.month)) {
      return false;
    }

    DateTime effectiveDue = DateTime(due.year, due.month, due.day);
    return today.isAfter(effectiveDue) || today.isAtSameMomentAs(effectiveDue);
  }

  /// Tanggal akhir batas toleransi 5 hari
  String get tanggalBatasToleransi {
    DateTime? due = DateTime.tryParse(tanggalJatuhTempo.trim());
    if (due == null) return tanggalJatuhTempo;

    final batas = DateTime(due.year, due.month, due.day + (hariToleransi - 1));
    return "${batas.year}-${batas.month.toString().padLeft(2, '0')}-${batas.day.toString().padLeft(2, '0')}";
  }

  /// Status aktif yang dihitung secara dinamis: "Lunas", "Lewat Tempo", atau "Menunggu"
  String get statusAktif {
    if (isLunasBulanIni) return "Lunas";
    if (isLewatTempo) return "Lewat Tempo";
    return "Menunggu";
  }

  /// Tanggal jatuh tempo efektif
  String get tanggalJatuhTempoSiklus {
    return tanggalJatuhTempo;
  }
}
