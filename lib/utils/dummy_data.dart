import '../models/product.dart';

class DummyData {
  static final List<Product> products = [
    Product(
      id: 'p1',
      name: 'Beige Trench Coat',
      description: 'A classic beige trench coat made from sustainable materials. Perfect for transitional weather and layering.',
      price: 18500.00,
      imageUrl: 'https://images.unsplash.com/photo-1515886657613-9f3515b0c78f?w=500&auto=format&fit=crop&q=60',
      category: 'Outerwear',
    ),
    Product(
      id: 'p2',
      name: 'Minimalist White Blouse',
      description: 'An essential white silk blouse with an oversized fit.',
      price: 5500.00,
      imageUrl: 'https://images.unsplash.com/photo-1539008835657-9e8e9680c956?w=500&auto=format&fit=crop&q=60',
      category: 'Tops',
    ),
    Product(
      id: 'p3',
      name: 'Structured Midi Skirt',
      description: 'A tailored midi skirt tailored from premium wool blend.',
      price: 8500.00,
      imageUrl: 'https://images.unsplash.com/photo-1434389670869-c4465ce35661?w=500&auto=format&fit=crop&q=60',
      category: 'Bottoms',
    ),
    Product(
      id: 'p4',
      name: 'Leather Crossbody Bag',
      description: 'A sleek, structured leather bag with gold hardware.',
      price: 25000.00,
      imageUrl: 'https://images.unsplash.com/photo-1550614000-4b95d4ed7942?w=500&auto=format&fit=crop&q=60',
      category: 'Accessories',
    ),
  ];

  static List<String> categories = [
    'All',
    'Outerwear',
    'Tops',
    'Bottoms',
    'Accessories',
  ];
}
