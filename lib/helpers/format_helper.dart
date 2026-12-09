class FormatHelper {
  /// Format angka string atau int menjadi format Rupiah dengan pemisah titik
  /// Contoh: "1200000" -> "Rp 1.200.000", 800000 -> "Rp 800.000"
  static String rupiah(dynamic amount) {
    if (amount == null) return "Rp 0";
    String str = amount.toString().replaceAll(RegExp(r'[^0-9]'), '');
    if (str.isEmpty) return "Rp 0";
    String formatted = str.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
    return "Rp $formatted";
  }

  /// Format angka saja dengan pemisah titik
  /// Contoh: "1200000" -> "1.200.000"
  static String angka(dynamic amount) {
    if (amount == null) return "0";
    String str = amount.toString().replaceAll(RegExp(r'[^0-9]'), '');
    if (str.isEmpty) return "0";
    return str.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }
}
