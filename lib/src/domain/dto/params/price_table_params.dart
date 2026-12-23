class PriceTableParams {
  const PriceTableParams({required this.name});

  final String name;

  @override
  bool operator ==(Object other) =>
      other is PriceTableParams && other.name == name;

  @override
  int get hashCode => name.hashCode;
}
