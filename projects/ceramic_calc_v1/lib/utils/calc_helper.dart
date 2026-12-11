class CalcHelper {
  /// Parse text input ke double, handle koma sebagai desimal,
  /// dan kembalikan 0 kalau kosong/invalid (bukan crash).
  static double parse(String text) {
    if (text.trim().isEmpty) return 0;
    return double.tryParse(text.replaceAll(',', '.')) ?? 0;
  }

  /// Format angka 2 desimal untuk ditampilkan di hasil.
  static String format(double value, {int decimals = 2}) {
    if (value.isNaN || value.isInfinite) return '0.${'0' * decimals}';
    return value.toStringAsFixed(decimals);
  }

  /// Divide yang aman dari pembagian nol -> hindari NaN/Infinity di UI.
  static double safeDivide(double a, double b) {
    if (b == 0) return 0;
    return a / b;
  }
}