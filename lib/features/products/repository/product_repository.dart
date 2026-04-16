import '../models/product_model.dart';

class ProductRepository {
  // Mock product data
  static const List<ProductModel> _allProducts = [
    ProductModel(
      id: '1',
      name: 'Nike Air Max',
      category: 'Shoes',
      price: 129.99,
      imageUrl: 'https://picsum.photos/id/21/300/300',
      rating: 4.5,
    ),
    ProductModel(
      id: '2',
      name: 'Adidas Hoodie',
      category: 'Clothing',
      price: 59.99,
      imageUrl: 'https://picsum.photos/id/22/300/300',
      rating: 4.2,
    ),
    ProductModel(
      id: '3',
      name: 'Samsung Galaxy Watch',
      category: 'Electronics',
      price: 299.99,
      imageUrl: 'https://picsum.photos/id/23/300/300',
      rating: 4.7,
    ),
    ProductModel(
      id: '4',
      name: 'Leather Sneakers',
      category: 'Shoes',
      price: 89.99,
      imageUrl: 'https://picsum.photos/id/24/300/300',
      rating: 4.0,
    ),
    ProductModel(
      id: '5',
      name: 'Wireless Earbuds',
      category: 'Electronics',
      price: 79.99,
      imageUrl: 'https://picsum.photos/id/25/300/300',
      rating: 4.3,
    ),
    ProductModel(
      id: '6',
      name: 'Denim Jacket',
      category: 'Clothing',
      price: 69.99,
      imageUrl: 'https://picsum.photos/id/26/300/300',
      rating: 4.1,
    ),
  ];

  Future<List<ProductModel>> fetchProducts(String category) async {
    await Future.delayed(const Duration(seconds: 1)); // simulate API

    if (category == 'All') return _allProducts;

    return _allProducts
        .where((p) => p.category == category)
        .toList();
  }

  static const List<String> categories = [
    'All',
    'Shoes',
    'Clothing',
    'Electronics',
  ];
}