class Validators {
  static String? notEmpty(String? v, String field) {
    if (v == null || v.trim().isEmpty) return '$field tidak boleh kosong';
    return null;
  }
}