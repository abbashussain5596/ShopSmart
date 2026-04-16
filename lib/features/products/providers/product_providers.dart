import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product_model.dart';
import '../repository/product_repository.dart';

// 1️⃣ Repository provider — single instance shared across the app
final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository();
});

// 2️⃣ Selected category — simple state, starts as 'All'
final selectedCategoryProvider = StateProvider<String>((ref) => 'All');

// 3️⃣ Products provider — fetches products based on selected category
//    Automatically re-runs when selectedCategoryProvider changes
final productsProvider = FutureProvider<List<ProductModel>>((ref) async {
  final category = ref.watch(selectedCategoryProvider); // 👈 reactive dependency
  final repository = ref.watch(productRepositoryProvider);

  return repository.fetchProducts(category);
});