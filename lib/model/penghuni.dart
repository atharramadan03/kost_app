class Penghuni {
  String? id;
  String nik;
  String namaPenghuni;
  String nomorKamar;
  String noTelp;
  String asalKota;
  String tanggalMasuk;

  Penghuni({
    this.id,
    required this.nik,
    required this.namaPenghuni,
    required this.nomorKamar,
    required this.noTelp,
    required this.asalKota,
    this.tanggalMasuk = "",
  });

  factory Penghuni.fromJson(Map<String, dynamic> json) => Penghuni(
        id: json["id"]?.toString(),
        nik: (json["nik"] ?? "").toString(),
        namaPenghuni: (json["nama_penghuni"] ?? "").toString(),
        nomorKamar: (json["nomor_kamar"] ?? "").toString(),
        noTelp: (json["no_telp"] ?? "").toString(),
        asalKota: (json["asal_kota"] ?? "").toString(),
        tanggalMasuk: (json["tanggal_masuk"] ?? json["tanggalMasuk"] ?? "").toString(),
      );

  Map<String, dynamic> toJson() => {
        "nik": nik,
        "nama_penghuni": namaPenghuni,
        "nomor_kamar": nomorKamar,
        "no_telp": noTelp,
        "asal_kota": asalKota,
        if (tanggalMasuk.isNotEmpty) "tanggal_masuk": tanggalMasuk,
      };
}

