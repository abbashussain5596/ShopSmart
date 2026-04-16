import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shop_smart/features/products/models/product_model.dart';
import 'package:shop_smart/features/products/providers/product_providers.dart';
import 'package:shop_smart/features/products/repository/product_repository.dart';
import 'mock_product_repository.dart';

void main() {
  late MockProductRepository mockRepo;

  // Fake products for testing
  final tShoes = [
    const ProductModel(
      id: '1',
      name: 'Nike Air Max',
      category: 'Shoes',
      price: 129.99,
      imageUrl: '',
      rating: 4.5,
    ),
  ];

  final tAllProducts = [
    const ProductModel(
      id: '1',
      name: 'Nike Air Max',
      category: 'Shoes',
      price: 129.99,
      imageUrl: '',
      rating: 4.5,
    ),
    const ProductModel(
      id: '2',
      name: 'Adidas Hoodie',
      category: 'Clothing',
      price: 59.99,
      imageUrl: '',
      rating: 4.2,
    ),
  ];

  setUp(() {
    mockRepo = MockProductRepository();
  });

  // Helper: creates a ProviderContainer with mock repo injected
  ProviderContainer makeContainer() {
    return ProviderContainer(
      overrides: [
        productRepositoryProvider.overrideWithValue(mockRepo),
      ],
    );
  }

  // ──────────────────────────────────────────────
  // selectedCategoryProvider tests
  // ──────────────────────────────────────────────
  group('selectedCategoryProvider -', () {
    test('initial value should be All', () {
      final container = makeContainer();
      addTearDown(container.dispose);

      expect(container.read(selectedCategoryProvider), 'All');
    });

    test('should update when category is changed', () {
      final container = makeContainer();
      addTearDown(container.dispose);

      container.read(selectedCategoryProvider.notifier).state = 'Shoes';

      expect(container.read(selectedCategoryProvider), 'Shoes');
    });
  });

  // ──────────────────────────────────────────────
  // productsProvider tests
  // ──────────────────────────────────────────────
  group('productsProvider -', () {
    test('should return all products when category is All', () async {
      when(() => mockRepo.fetchProducts('All'))
          .thenAnswer((_) async => tAllProducts);

      final container = makeContainer();
      addTearDown(container.dispose);

      // Wait for the FutureProvider to resolve
      final result = await container.read(productsProvider.future);

      expect(result, tAllProducts);
      expect(result.length, 2);
    });

    test('should return filtered products when category changes', () async {
      when(() => mockRepo.fetchProducts('All'))
          .thenAnswer((_) async => tAllProducts);
      when(() => mockRepo.fetchProducts('Shoes'))
          .thenAnswer((_) async => tShoes);

      final container = makeContainer();
      addTearDown(container.dispose);

      // Initially loads 'All'
      await container.read(productsProvider.future);

      // Change category to Shoes
      container.read(selectedCategoryProvider.notifier).state = 'Shoes';

      // Wait for re-fetch
      final result = await container.read(productsProvider.future);

      expect(result, tShoes);
      expect(result.every((p) => p.category == 'Shoes'), isTrue);
    });

    test('should call fetchProducts with correct category', () async {
      when(() => mockRepo.fetchProducts('Electronics'))
          .thenAnswer((_) async => []);

      final container = makeContainer();
      addTearDown(container.dispose);

      container.read(selectedCategoryProvider.notifier).state = 'Electronics';

      await container.read(productsProvider.future);

      verify(() => mockRepo.fetchProducts('Electronics')).called(1);
    });

    test('productsProvider should be in loading state initially', () {
      when(() => mockRepo.fetchProducts(any()))
          .thenAnswer((_) async => tAllProducts);

      final container = makeContainer();
      addTearDown(container.dispose);

      // Read synchronously — should be loading
      final state = container.read(productsProvider);

      expect(state, isA<AsyncLoading>());
    });

    test('productsProvider should be in error state when repo throws', () async {
      when(() => mockRepo.fetchProducts(any()))
          .thenThrow(Exception('Network error'));

      final container = makeContainer();
      addTearDown(container.dispose);

      // Wait for it to settle into error state
      await expectLater(
        container.read(productsProvider.future),
        throwsA(isA<Exception>()),
      );

      final state = container.read(productsProvider);
      expect(state, isA<AsyncError>());
    });
  });
}