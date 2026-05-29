class ShippingAddress {
  final String id;
  final String name;
  final String addressLine;
  final String city;
  final String zipCode;
  final String country;
  final bool isDefault;

  ShippingAddress({
    required this.id,
    required this.name,
    required this.addressLine,
    required this.city,
    required this.zipCode,
    required this.country,
    required this.isDefault,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'addressLine': addressLine,
      'city': city,
      'zipCode': zipCode,
      'country': country,
      'isDefault': isDefault,
    };
  }

  factory ShippingAddress.fromMap(Map<String, dynamic> map) {
    return ShippingAddress(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      addressLine: map['addressLine'] ?? '',
      city: map['city'] ?? '',
      zipCode: map['zipCode'] ?? '',
      country: map['country'] ?? '',
      isDefault: map['isDefault'] ?? false,
    );
  }
}
