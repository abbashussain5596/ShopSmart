import '../../products/models/product_model.dart';
import '../../products/repository/product_repository.dart';

class SearchRepository {
  // Reuse product data for searching
  static const List<ProductModel> _allProducts =
      ProductRepository.allProducts; // make _allProducts public with 'all'

  Future<List<ProductModel>> search(String query) async {
    await Future.delayed(const Duration(milliseconds: 300)); // simulate API

    if (query.trim().isEmpty) return [];

    final lowerQuery = query.toLowerCase();

    return _allProducts
        .where((p) =>
    p.name.toLowerCase().contains(lowerQuery) ||
        p.category.toLowerCase().contains(lowerQuery))
        .toList();
  }
}