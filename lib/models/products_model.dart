class ProductModel {
  String? status;
  Meta? meta;
  List<Data>? data;

  ProductModel({this.status, this.meta, this.data});

  ProductModel.fromJson(Map<String, dynamic> json) {
    status = json['status'] as String?;
    meta = json['meta'] != null
        ? Meta.fromJson(Map<String, dynamic>.from(json['meta'] as Map))
        : null;
    if (json['data'] != null) {
      data = <Data>[];
      for (final item in (json['data'] as List)) {
        data!.add(Data.fromJson(Map<String, dynamic>.from(item as Map)));
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> result = <String, dynamic>{};
    result['status'] = status;
    if (meta != null) {
      result['meta'] = meta!.toJson();
    }
    if (data != null) {
      result['data'] = data!.map((v) => v.toJson()).toList();
    }
    return result;
  }
}

class Meta {
  String? title;
  String? description;
  String? copyright;
  String? generated;
  int? count;

  Meta({
    this.title,
    this.description,
    this.copyright,
    this.generated,
    this.count,
  });

  Meta.fromJson(Map<String, dynamic> json) {
    title = json['title'] as String?;
    description = json['description'] as String?;
    copyright = json['copyright'] as String?;
    generated = json['generated'] as String?;
    count = json['count'] as int?;
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'copyright': copyright,
      'generated': generated,
      'count': count,
    };
  }
}

class Data {
  int? id;
  String? name;
  String? tagline;
  String? description;
  String? price;
  String? currency;
  String? image;
  String? localImage;
  Map<String, dynamic>? specs;

  Data({
    this.id,
    this.name,
    this.tagline,
    this.description,
    this.price,
    this.currency,
    this.image,
    this.localImage,
    this.specs,
  });

  /// Yerel fallback asset yolu (internet kesildiğinde veya ağ görseli yüklenemediğinde kullanılır)
  String get fallbackAssetPath {
    if (localImage != null && localImage!.isNotEmpty) {
      return localImage!;
    }
    if (id != null) {
      return 'assets/images/products/product_$id.png';
    }
    return '';
  }

  /// Fiyat metnini (ör. "$1,599") sayısal değere çevirir (sepet toplamı hesaplamak için)
  double get numericPrice {
    if (price == null || price!.isEmpty) return 0.0;
    final cleaned = price!.replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(cleaned) ?? 0.0;
  }

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'] as int?;
    name = json['name'] as String?;
    tagline = json['tagline'] as String?;
    description = json['description'] as String?;
    price = json['price'] as String?;
    currency = json['currency'] as String?;
    image = json['image'] as String?;
    localImage = json['localImage'] as String?;
    specs = json['specs'] != null
        ? Map<String, dynamic>.from(json['specs'] as Map)
        : null;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'tagline': tagline,
      'description': description,
      'price': price,
      'currency': currency,
      'image': image,
      'localImage': localImage,
      'specs': specs,
    };
  }
}
