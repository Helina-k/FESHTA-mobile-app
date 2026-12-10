enum CatalogCategory {
  food('Food & Catering'),
  drinks('Beverages & Bar'),
  decoration('Decoration & Floral'),
  entertainment('Entertainment'),
  venue('Venues');

  const CatalogCategory(this.label);
  final String label;
}

class CatalogItem {
  const CatalogItem({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    required this.unit,
    this.isActive = true,
    this.isPopular = false,
    this.capacity,
  });

  final String id;
  final String name;
  final String description;
  final CatalogCategory category;
  final double price;
  final String unit;
  final bool isActive;
  final bool isPopular;
  final int? capacity;

  CatalogItem copyWith({
    String? name,
    String? description,
    CatalogCategory? category,
    double? price,
    String? unit,
    bool? isActive,
    bool? isPopular,
    int? capacity,
  }) {
    return CatalogItem(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      price: price ?? this.price,
      unit: unit ?? this.unit,
      isActive: isActive ?? this.isActive,
      isPopular: isPopular ?? this.isPopular,
      capacity: capacity ?? this.capacity,
    );
  }
}

class EventPackage {
  const EventPackage({
    required this.id,
    required this.name,
    required this.tagline,
    required this.eventType,
    required this.basePrice,
    required this.guestRange,
    required this.includedServices,
    this.isActive = true,
    this.isFeatured = false,
  });

  final String id;
  final String name;
  final String tagline;
  final String eventType;
  final double basePrice;
  final String guestRange;
  final List<String> includedServices;
  final bool isActive;
  final bool isFeatured;

  EventPackage copyWith({
    String? name,
    String? tagline,
    String? eventType,
    double? basePrice,
    String? guestRange,
    List<String>? includedServices,
    bool? isActive,
    bool? isFeatured,
  }) {
    return EventPackage(
      id: id,
      name: name ?? this.name,
      tagline: tagline ?? this.tagline,
      eventType: eventType ?? this.eventType,
      basePrice: basePrice ?? this.basePrice,
      guestRange: guestRange ?? this.guestRange,
      includedServices: includedServices ?? this.includedServices,
      isActive: isActive ?? this.isActive,
      isFeatured: isFeatured ?? this.isFeatured,
    );
  }
}
