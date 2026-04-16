import 'package:flutter_test/flutter_test.dart';
import 'package:shop_smart/features/products/repository/product_repository.dart';

void main() {
  late ProductRepository repository;

  setUp(() {
    repository = ProductRepository();
  });

  group('ProductRepository -', () {
    test('fetchProducts returns all products when category is All', () async {
      final products = await repository.fetchProducts('All');

      expect(products, isNotEmpty);
      expect(products.length, 6); // based on your mock data
    });

    test('fetchProducts returns only Shoes when category is Shoes', () async {
      final products = await repository.fetchProducts('Shoes');

      expect(products, isNotEmpty);
      expect(products.every((p) => p.category == 'Shoes'), isTrue);
    });

    test('fetchProducts returns only Electronics when category is Electronics',
            () async {
          final products = await repository.fetchProducts('Electronics');

          expect(products.every((p) => p.category == 'Electronics'), isTrue);
        });

    test('fetchProducts returns empty list for unknown category', () async {
      final products = await repository.fetchProducts('Unknown');

      expect(products, isEmpty);
    });

    test('categories list contains All, Shoes, Clothing, Electronics', () {
      expect(ProductRepository.categories,
          containsAll(['All', 'Shoes', 'Clothing', 'Electronics']));
    });
  });
}