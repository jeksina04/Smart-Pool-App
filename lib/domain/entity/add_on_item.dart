class AddOnItemEntity {
  final String id;
  final String title;
  final String description;
  final int priceInCents;
  final bool isBuyable;
  final bool requiresQuote;

  const AddOnItemEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.priceInCents,
    required this.isBuyable,
    required this.requiresQuote,
  });
}