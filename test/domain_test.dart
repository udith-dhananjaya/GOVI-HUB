import 'package:flutter_test/flutter_test.dart';
import 'package:govihub/services/auth_service.dart';
import 'package:govihub/services/product_service.dart';
import 'package:govihub/services/purchase_request_service.dart';
import 'package:govihub/services/user_profile_service.dart';

Product product({
  required String district,
  int quantity = 2000,
  int price = 9000,
  ProductUnit unit = ProductUnit.kg,
  bool available = true,
}) => Product(
  id: district,
  ownerUid: 'farmer',
  name: 'Tomatoes',
  category: ProductCategory.vegetables,
  unit: unit,
  quantityMilli: quantity,
  priceCents: price,
  district: district,
  location: 'Town',
  description: 'Fresh tomatoes',
  available: available,
);

void main() {
  test('Sri Lankan mobile inputs normalize to E.164', () {
    for (final format in [
      '0771234567',
      '+94 77 123 4567',
      '0094-77-123-4567',
      '94771234567',
      '771234567',
    ]) {
      expect(normalizeSriLankanMobile(format), '+94771234567');
    }
    for (final invalid in [
      '',
      '+91 77 123 4567',
      '077123456',
      '07712345678',
      '0111234567',
      '077a234567',
      '+940771234567',
    ]) {
      expect(normalizeSriLankanMobile(invalid), isNull);
    }
  });

  test('Legacy profile name is accepted and unknown roles are rejected', () {
    final profile = UserProfile.fromDocument('uid', {
      'name': 'Existing farmer',
      'role': 'farmer',
    });
    expect(profile.uid, 'uid');
    expect(profile.fullName, 'Existing farmer');
    expect(profile.role, UserRole.farmer);
    expect(
      () => UserProfile.fromDocument('uid', {'role': 'admin'}),
      throwsFormatException,
    );
  });

  test(
    'Matching excludes wrong units, excessive prices and insufficient stock',
    () {
      final preferred = product(district: 'Matara');
      final alternative = product(district: 'Galle', price: 7000);
      final result = filterProducts(
        [
          alternative,
          preferred,
          product(district: 'Kandy', unit: ProductUnit.piece),
          product(district: 'Badulla', available: false),
          product(district: 'Colombo', quantity: 1000),
          product(district: 'Kurunegala', price: 10001),
        ],
        search: ' TOMATO ',
        district: 'Matara',
        unit: ProductUnit.kg,
        minQuantity: 2000,
        maxPrice: 10000,
        preferDistrict: true,
      );

      expect(result, [preferred, alternative]);
    },
  );

  test('Listing comparison detects a price or availability change', () {
    final original = product(district: 'Matara');
    expect(original.hasSameListing(product(district: 'Matara')), isTrue);
    expect(
      original.hasSameListing(product(district: 'Matara', price: 10000)),
      isFalse,
    );
    expect(
      original.hasSameListing(product(district: 'Matara', available: false)),
      isFalse,
    );
  });

  test('Fixed precision calculations round purchase totals to LKR cents', () {
    expect(parseDecimal('80.25', 2), 8025);
    expect(parseDecimal('1.125', 3), 1125);
    expect(parseDecimal('1.125', 2), isNull);
    expect(parseDecimal('NaN', 2), isNull);
    expect(parseDecimal('1000000', 2), isNull);
    expect(decimalText(estimateTotal(8025, 1125), 2), '90.28');
  });
}
