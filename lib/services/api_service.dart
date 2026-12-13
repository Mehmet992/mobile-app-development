import 'dart:convert';
import 'dart:developer';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import '../models/products_model.dart';

class ProductsFetchResult {
  final ProductModel model;
  final bool isFromLocalFallback;
  final bool isFromCache;

  const ProductsFetchResult({
    required this.model,
    required this.isFromLocalFallback,
    this.isFromCache = false,
  });
}

class ApiService {
  static const String productsEndpoint = 'https://wantapi.com/products.php';
  static const String bannerUrl = 'https://wantapi.com/assets/banner.png';
  static const String localProductsJsonPath = 'assets/data/products.json';
  static const String localBannerAssetPath = 'assets/images/banner.png';
  static const Duration cacheDuration = Duration(minutes: 5);

  static ProductsFetchResult? _cachedResult;
  static DateTime? _cachedAt;

  /// Önce bellek önbelleğini kontrol eder (forceRefresh=true değilse).
  /// Önbellek yoksa veya süresi dolduysa canlı API'den (wantapi.com/products.php) çeker;
  /// internet bağlantısı yoksa otomatik olarak yerel JSON yedeğine düşer.
  Future<ProductsFetchResult> fetchProducts({bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedResult != null && _cachedAt != null) {
      final isFresh = DateTime.now().difference(_cachedAt!) < cacheDuration;
      if (isFresh) {
        log('Ürünler bellek önbelleğinden (cache) yüklendi.');
        return ProductsFetchResult(
          model: _cachedResult!.model,
          isFromLocalFallback: _cachedResult!.isFromLocalFallback,
          isFromCache: true,
        );
      }
    }

    try {
      final response = await http
          .get(Uri.parse(productsEndpoint))
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final decodedData = jsonDecode(response.body) as Map<String, dynamic>;
        final result = ProductsFetchResult(
          model: ProductModel.fromJson(decodedData),
          isFromLocalFallback: false,
          isFromCache: false,
        );
        _cachedResult = result;
        _cachedAt = DateTime.now();
        return result;
      }
      log(
        'API beklenmeyen durum kodu döndürdü (${response.statusCode}), yerel JSON yedeğine geçiliyor.',
      );
    } catch (e) {
      log('Canlı API isteği başarısız oldu ($e), yerel JSON yedeğine geçiliyor.');
    }

    final localModel = await loadLocalProducts();
    final fallbackResult = ProductsFetchResult(
      model: localModel,
      isFromLocalFallback: true,
      isFromCache: false,
    );
    _cachedResult = fallbackResult;
    _cachedAt = DateTime.now();
    return fallbackResult;
  }

  /// Yerel assets/data/products.json dosyasını okuyup ProductModel'e çevirir.
  Future<ProductModel> loadLocalProducts() async {
    final jsonString = await rootBundle.loadString(localProductsJsonPath);
    final decodedData = jsonDecode(jsonString) as Map<String, dynamic>;
    return ProductModel.fromJson(decodedData);
  }
}
