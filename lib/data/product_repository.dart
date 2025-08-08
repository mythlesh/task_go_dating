import 'dart:async';
import 'dart:math';
import '../models/product.dart';
import 'database_helper.dart';

enum DataSource { cache, network }

class ProductRepository {
  static const Duration _networkDelay = Duration(seconds: 2);

  final DatabaseHelper _dbHelper = DatabaseHelper();

  static const double _failureRate = 0.1;

  Stream<List<Product>> getProducts() async* {
    final cachedProducts = await _getFromCache();
    if (cachedProducts.isNotEmpty) {
      yield cachedProducts;
    }

    try {
      final networkData = await _fetchFromNetwork();
      await _saveToCache(networkData);
      yield networkData;
    } catch (e) {
      if (cachedProducts.isNotEmpty) {
        yield cachedProducts;
      } else {
        rethrow;
      }
    }
  }

  Future<List<Product>> refreshProducts() async {
    try {
      final data = await _fetchFromNetwork();
      await _saveToCache(data);
      return data;
    } catch (e) {
      final cachedData = await _getFromCache();
      if (cachedData.isNotEmpty) {
        return cachedData;
      }
      rethrow;
    }
  }

  Future<List<Product>> _getFromCache() async {
    final isValid = await _dbHelper.isCacheValid();
    if (!isValid) return [];

    return await _dbHelper.getProducts();
  }

  Future<void> _saveToCache(List<Product> products) async {
    await _dbHelper.saveProducts(products);
  }

  Future<List<Product>> _fetchFromNetwork() async {
    await Future.delayed(_networkDelay);

    if (Random().nextDouble() < _failureRate) {
      throw Exception('Network request failed');
    }

    return _generateMockProducts();
  }

  List<Product> _generateMockProducts() {
    final categories = [
      'Electronics',
      'Clothing',
      'Books',
      'Home & Garden',
      'Sports',
    ];
    final products = <Product>[];

    for (int i = 1; i <= 20; i++) {
      final category = categories[Random().nextInt(categories.length)];
      final price = (Random().nextDouble() * 1000 + 10).roundToDouble();
      final rating = (Random().nextDouble() * 5).roundToDouble();
      final reviewCount = Random().nextInt(1000) + 10;

      products.add(
        Product(
          id: i,
          name: 'Product $i - $category',
          description:
              'This is a sample description for product $i in the $category category. '
              'It features high quality materials and excellent craftsmanship.',
          price: price,
          imageUrl: 'https://picsum.photos/200/200?random=$i',
          category: category,
          rating: rating,
          reviewCount: reviewCount,
          inStock: Random().nextBool(),
        ),
      );
    }

    return products;
  }

  Future<void> clearCache() async {
    await _dbHelper.clearCache();
  }

  Future<bool> get hasValidCache async {
    return await _dbHelper.isCacheValid();
  }

  Future<Duration?> get cacheAge async {
    final lastUpdated = await _dbHelper.getLastUpdated();
    if (lastUpdated == null) return null;
    return DateTime.now().difference(lastUpdated);
  }

  Future<void> dispose() async {
    await _dbHelper.close();
  }
}
