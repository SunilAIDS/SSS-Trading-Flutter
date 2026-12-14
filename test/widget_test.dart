import 'package:flutter_test/flutter_test.dart';

import 'package:sss_trading_app/models/product.dart';

void main() {
  group('Product model', () {
    test('parses backend JSON and computes discount', () {
      final product = Product.fromJson({
        'id': 42,
        'name': 'Elite Bridal Pick - Samuthrika',
        'description': 'Real 3D embossed body',
        'price': 1649,
        'original_price': 6000,
        'category': 'Sarees',
        'subcategory': 'Bridal',
        'zari_type': 'Copper Jari 110 Karizma',
        'image_url': '/saree-images/saree-12.jpeg',
        'featured': 1,
      });

      expect(product.id, '42');
      expect(product.price, 1649);
      expect(product.originalPrice, 6000);
      expect(product.discountPercent, 73);
      expect(product.isBridalPick, isTrue);
    });

    test('handles missing optional fields safely', () {
      final product = Product.fromJson({'id': 'p1', 'name': 'Test', 'price': 999});

      expect(product.originalPrice, isNull);
      expect(product.discountPercent, 0);
      expect(product.isBridalPick, isFalse);
      expect(product.category, '');
    });

    test('round-trips through JSON', () {
      final original = Product.fromJson({
        'id': 'abc',
        'name': 'Silk Saree',
        'price': 1649,
        'original_price': 6000,
        'category': 'Sarees',
      });

      final restored = Product.fromJson(original.toJson());
      expect(restored.id, original.id);
      expect(restored.price, original.price);
      expect(restored.discountPercent, original.discountPercent);
    });
  });
}
