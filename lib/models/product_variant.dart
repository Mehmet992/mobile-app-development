import 'package:flutter/material.dart';
import 'products_model.dart';

class ProductColorOption {
  final String name;
  final Color color;

  const ProductColorOption({
    required this.name,
    required this.color,
  });
}

class ProductConfigOption {
  final String label;
  final double priceDelta;

  const ProductConfigOption({
    required this.label,
    this.priceDelta = 0,
  });
}

class ProductVariantSpec {
  final String category;
  final List<ProductColorOption> colors;
  final String optionTitle;
  final List<ProductConfigOption> options;

  const ProductVariantSpec({
    required this.category,
    required this.colors,
    required this.optionTitle,
    required this.options,
  });
}

/// 20 ürünün her biri için kategori, gerçekçi renk seçenekleri ve
/// depolama / boyut varyantlarını yöneten yardımcı katalog.
class ProductVariantCatalog {
  static const List<String> categories = [
    'All',
    'iPhone',
    'Mac',
    'iPad',
    'Watch & Vision',
    'Audio',
  ];

  static String formatPrice(double value) {
    final rounded = value.round().toString();
    final formatted = rounded.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]},',
    );
    return '\$$formatted';
  }

  static ProductVariantSpec forProduct(Data product) {
    final name = (product.name ?? '').toLowerCase();

    // iPhone serisi
    if (name.contains('iphone 15 pro')) {
      return const ProductVariantSpec(
        category: 'iPhone',
        colors: [
          ProductColorOption(name: 'Natural Titanium', color: Color(0xFFB8B2A6)),
          ProductColorOption(name: 'Blue Titanium', color: Color(0xFF3E4A59)),
          ProductColorOption(name: 'White Titanium', color: Color(0xFFF2F1ED)),
          ProductColorOption(name: 'Black Titanium', color: Color(0xFF353638)),
        ],
        optionTitle: 'Storage',
        options: [
          ProductConfigOption(label: '128GB', priceDelta: 0),
          ProductConfigOption(label: '256GB', priceDelta: 100),
          ProductConfigOption(label: '512GB', priceDelta: 300),
          ProductConfigOption(label: '1TB', priceDelta: 500),
        ],
      );
    }

    if (name.contains('iphone 15')) {
      return const ProductVariantSpec(
        category: 'iPhone',
        colors: [
          ProductColorOption(name: 'Pink', color: Color(0xFFF3D1DC)),
          ProductColorOption(name: 'Yellow', color: Color(0xFFF7E9A6)),
          ProductColorOption(name: 'Green', color: Color(0xFFD5E4D3)),
          ProductColorOption(name: 'Blue', color: Color(0xFFD6E5F3)),
          ProductColorOption(name: 'Black', color: Color(0xFF35383C)),
        ],
        optionTitle: 'Storage',
        options: [
          ProductConfigOption(label: '128GB', priceDelta: 0),
          ProductConfigOption(label: '256GB', priceDelta: 100),
          ProductConfigOption(label: '512GB', priceDelta: 300),
        ],
      );
    }

    if (name.contains('iphone')) {
      return const ProductVariantSpec(
        category: 'iPhone',
        colors: [
          ProductColorOption(name: 'Blue', color: Color(0xFFA0B8CC)),
          ProductColorOption(name: 'Midnight', color: Color(0xFF2B313B)),
          ProductColorOption(name: 'Starlight', color: Color(0xFFF4EFE6)),
          ProductColorOption(name: 'Red', color: Color(0xFFC82333)),
        ],
        optionTitle: 'Storage',
        options: [
          ProductConfigOption(label: '128GB', priceDelta: 0),
          ProductConfigOption(label: '256GB', priceDelta: 100),
        ],
      );
    }

    // Mac serisi
    if (name.contains('imac')) {
      return const ProductVariantSpec(
        category: 'Mac',
        colors: [
          ProductColorOption(name: 'Blue', color: Color(0xFF4A78A8)),
          ProductColorOption(name: 'Green', color: Color(0xFF4D8A6B)),
          ProductColorOption(name: 'Pink', color: Color(0xFFD96B84)),
          ProductColorOption(name: 'Silver', color: Color(0xFFD8DADF)),
          ProductColorOption(name: 'Yellow', color: Color(0xFFE6C256)),
          ProductColorOption(name: 'Orange', color: Color(0xFFE37E4F)),
          ProductColorOption(name: 'Purple', color: Color(0xFF7D6CA8)),
        ],
        optionTitle: 'Memory & SSD',
        options: [
          ProductConfigOption(label: '8GB / 256GB', priceDelta: 0),
          ProductConfigOption(label: '16GB / 512GB', priceDelta: 400),
        ],
      );
    }

    if (name.contains('macbook pro')) {
      return const ProductVariantSpec(
        category: 'Mac',
        colors: [
          ProductColorOption(name: 'Space Black', color: Color(0xFF2C2D30)),
          ProductColorOption(name: 'Silver', color: Color(0xFFD9DCE0)),
        ],
        optionTitle: 'SSD Storage',
        options: [
          ProductConfigOption(label: '512GB', priceDelta: 0),
          ProductConfigOption(label: '1TB', priceDelta: 200),
          ProductConfigOption(label: '2TB', priceDelta: 600),
        ],
      );
    }

    if (name.contains('macbook')) {
      return const ProductVariantSpec(
        category: 'Mac',
        colors: [
          ProductColorOption(name: 'Midnight', color: Color(0xFF2B323F)),
          ProductColorOption(name: 'Starlight', color: Color(0xFFEBE4D8)),
          ProductColorOption(name: 'Space Gray', color: Color(0xFF7E8287)),
          ProductColorOption(name: 'Silver', color: Color(0xFFDCE0E4)),
        ],
        optionTitle: 'SSD Storage',
        options: [
          ProductConfigOption(label: '256GB', priceDelta: 0),
          ProductConfigOption(label: '512GB', priceDelta: 200),
          ProductConfigOption(label: '1TB', priceDelta: 400),
        ],
      );
    }

    // iPad serisi
    if (name.contains('ipad')) {
      return const ProductVariantSpec(
        category: 'iPad',
        colors: [
          ProductColorOption(name: 'Space Gray', color: Color(0xFF75797F)),
          ProductColorOption(name: 'Starlight', color: Color(0xFFE9E2D7)),
          ProductColorOption(name: 'Blue', color: Color(0xFF8EAEC4)),
          ProductColorOption(name: 'Purple', color: Color(0xFFB5A9C9)),
        ],
        optionTitle: 'Storage',
        options: [
          ProductConfigOption(label: '128GB Wi-Fi', priceDelta: 0),
          ProductConfigOption(label: '256GB Wi-Fi', priceDelta: 100),
          ProductConfigOption(label: '256GB + 5G', priceDelta: 250),
        ],
      );
    }

    // Watch & Vision serisi
    if (name.contains('watch ultra')) {
      return const ProductVariantSpec(
        category: 'Watch & Vision',
        colors: [
          ProductColorOption(name: 'Orange Alpine', color: Color(0xFFE86A33)),
          ProductColorOption(name: 'Blue Ocean', color: Color(0xFF39618C)),
          ProductColorOption(name: 'Olive Alpine', color: Color(0xFF5D6A54)),
        ],
        optionTitle: 'Band Size',
        options: [
          ProductConfigOption(label: '49mm S/M', priceDelta: 0),
          ProductConfigOption(label: '49mm M/L', priceDelta: 0),
        ],
      );
    }

    if (name.contains('watch')) {
      return const ProductVariantSpec(
        category: 'Watch & Vision',
        colors: [
          ProductColorOption(name: 'Midnight', color: Color(0xFF282E38)),
          ProductColorOption(name: 'Starlight', color: Color(0xFFEDE5D8)),
          ProductColorOption(name: 'Silver', color: Color(0xFFD9DCE0)),
          ProductColorOption(name: 'Pink', color: Color(0xFFF0C6D0)),
        ],
        optionTitle: 'Case Size',
        options: [
          ProductConfigOption(label: '41mm GPS', priceDelta: 0),
          ProductConfigOption(label: '45mm GPS', priceDelta: 30),
          ProductConfigOption(label: '45mm GPS+5G', priceDelta: 130),
        ],
      );
    }

    if (name.contains('vision')) {
      return const ProductVariantSpec(
        category: 'Watch & Vision',
        colors: [
          ProductColorOption(name: 'Silver Aluminum', color: Color(0xFFD8DCE0)),
        ],
        optionTitle: 'Storage',
        options: [
          ProductConfigOption(label: '256GB', priceDelta: 0),
          ProductConfigOption(label: '512GB', priceDelta: 200),
          ProductConfigOption(label: '1TB', priceDelta: 400),
        ],
      );
    }

    // Audio serisi
    if (name.contains('homepod mini')) {
      return const ProductVariantSpec(
        category: 'Audio',
        colors: [
          ProductColorOption(name: 'Orange', color: Color(0xFFE96E43)),
          ProductColorOption(name: 'Blue', color: Color(0xFF3D6483)),
          ProductColorOption(name: 'Yellow', color: Color(0xFFF3C84B)),
          ProductColorOption(name: 'Midnight', color: Color(0xFF2B3038)),
          ProductColorOption(name: 'White', color: Color(0xFFF1F2F4)),
        ],
        optionTitle: 'Pack',
        options: [
          ProductConfigOption(label: 'Single', priceDelta: 0),
          ProductConfigOption(label: 'Stereo Pair (2x)', priceDelta: 90),
        ],
      );
    }

    if (name.contains('homepod')) {
      return const ProductVariantSpec(
        category: 'Audio',
        colors: [
          ProductColorOption(name: 'Midnight', color: Color(0xFF2C313A)),
          ProductColorOption(name: 'White', color: Color(0xFFF0F1F3)),
        ],
        optionTitle: 'Pack',
        options: [
          ProductConfigOption(label: 'Single', priceDelta: 0),
          ProductConfigOption(label: 'Stereo Pair (2x)', priceDelta: 280),
        ],
      );
    }

    if (name.contains('airpods max')) {
      return const ProductVariantSpec(
        category: 'Audio',
        colors: [
          ProductColorOption(name: 'Sky Blue', color: Color(0xFF8AA8BE)),
          ProductColorOption(name: 'Space Gray', color: Color(0xFF5A5D62)),
          ProductColorOption(name: 'Silver', color: Color(0xFFE0E2E5)),
          ProductColorOption(name: 'Green', color: Color(0xFF9EB5A2)),
          ProductColorOption(name: 'Pink', color: Color(0xFFE4A2A8)),
        ],
        optionTitle: 'Edition',
        options: [
          ProductConfigOption(label: 'Standard', priceDelta: 0),
          ProductConfigOption(label: '+ AppleCare', priceDelta: 59),
        ],
      );
    }

    if (name.contains('airpods')) {
      return const ProductVariantSpec(
        category: 'Audio',
        colors: [
          ProductColorOption(name: 'White', color: Color(0xFFF4F5F7)),
        ],
        optionTitle: 'Edition',
        options: [
          ProductConfigOption(label: 'USB-C Standard', priceDelta: 0),
          ProductConfigOption(label: '+ AppleCare', priceDelta: 29),
        ],
      );
    }

    return const ProductVariantSpec(
      category: 'Audio',
      colors: [
        ProductColorOption(name: 'Standard', color: Color(0xFF44474D)),
      ],
      optionTitle: 'Option',
      options: [
        ProductConfigOption(label: 'Standard', priceDelta: 0),
      ],
    );
  }
}
