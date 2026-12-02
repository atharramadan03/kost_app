class Kamar {
  String? id;
  String nomorKamar;
  String tipeKamar;
  String hargaBulanan;
  String statusKamar;

  Kamar({
    this.id,
    required this.nomorKamar,
    required this.tipeKamar,
    required this.hargaBulanan,
    required this.statusKamar,
  });

  factory Kamar.fromJson(Map<String, dynamic> json) => Kamar(
        id: json["id"]?.toString(),
        nomorKamar: (json["nomor_kamar"] ?? "").toString(),
        tipeKamar: (json["tipe_kamar"] ?? "").toString(),
        hargaBulanan: (json["harga_bulanan"] ?? "").toString(),
        statusKamar: (json["status_kamar"] ?? "").toString(),
      );

  Map<String, dynamic> toJson() => {
        "nomor_kamar": nomorKamar,
        "tipe_kamar": tipeKamar,
        "harga_bulanan": hargaBulanan,
        "status_kamar": statusKamar,
      };
}
