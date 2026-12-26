/// Ачааны төлөвийн дараалал. Зөвхөн нэг алхам урагш шилжинэ.
enum ParcelStatus {
  registered('Бүртгүүлсэн'),
  inWarehouse('Агуулахад ирсэн'),
  inTransit('Тээвэрлэж байна'),
  arrivedUb('УБ-д ирсэн'),
  delivered('Олгосон');

  const ParcelStatus(this.label);

  final String label;

  /// Дараагийн төлөв, сүүлийн төлөвт null.
  ParcelStatus? get next => index + 1 < ParcelStatus.values.length
      ? ParcelStatus.values[index + 1]
      : null;

  static ParcelStatus fromName(String name) =>
      ParcelStatus.values.firstWhere((s) => s.name == name);
}
