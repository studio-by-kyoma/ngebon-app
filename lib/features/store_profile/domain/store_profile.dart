class StoreProfile {
  const StoreProfile({
    this.name = '',
    this.address = '',
    this.whatsapp = '',
  });

  final String name;
  final String address;

  /// Format internasional tanpa '+', misalnya 6281234567890. Kosong = belum diisi.
  final String whatsapp;

  bool get isEmpty => name.isEmpty;
}