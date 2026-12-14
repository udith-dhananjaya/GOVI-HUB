import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

enum ProductCategory { vegetables, fruits, grains, other }

enum ProductUnit { kg, gram, litre, piece }

const sriLankanDistricts = [
  'Ampara',
  'Anuradhapura',
  'Badulla',
  'Batticaloa',
  'Colombo',
  'Galle',
  'Gampaha',
  'Hambantota',
  'Jaffna',
  'Kalutara',
  'Kandy',
  'Kegalle',
  'Kilinochchi',
  'Kurunegala',
  'Mannar',
  'Matale',
  'Matara',
  'Monaragala',
  'Mullaitivu',
  'Nuwara Eliya',
  'Polonnaruwa',
  'Puttalam',
  'Ratnapura',
  'Trincomalee',
  'Vavuniya',
];

class Product {
  const Product({
    required this.id,
    required this.ownerUid,
    required this.name,
    required this.category,
    required this.unit,
    required this.quantityMilli,
    required this.priceCents,
    required this.district,
    required this.location,
    required this.description,
    required this.available,
    this.archived = false,
    this.imageUrl,
  });

  final String id;
  final String ownerUid;
  final String name;
  final ProductCategory category;
  final ProductUnit unit;
  final int quantityMilli;
  final int priceCents;
  final String district;
  final String location;
  final String description;
  final bool available;
  final bool archived;
  final String? imageUrl;

  bool get inStock => available && !archived && quantityMilli > 0;
  String get quantityText => '${decimalText(quantityMilli, 3)} ${unit.name}';
  String get priceText => 'Rs. ${decimalText(priceCents, 2)} / ${unit.name}';

  bool hasSameListing(Product other) =>
      id == other.id && mapEquals(toFields(), other.toFields());

  factory Product.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data()!;
    return Product(
      id: snapshot.id,
      ownerUid: data['ownerUid'] as String,
      name: data['name'] as String,
      category: ProductCategory.values.byName(data['category'] as String),
      unit: ProductUnit.values.byName(data['unit'] as String),
      quantityMilli: data['quantityMilli'] as int,
      priceCents: data['priceCents'] as int,
      district: data['district'] as String,
      location: data['location'] as String,
      description: data['description'] as String,
      available: data['available'] as bool,
      archived: data['archived'] as bool? ?? false,
      imageUrl: data['imageUrl'] as String?,
    );
  }

  Map<String, Object?> toFields() => {
    'ownerUid': ownerUid,
    'name': name,
    'category': category.name,
    'unit': unit.name,
    'quantityMilli': quantityMilli,
    'priceCents': priceCents,
    'district': district,
    'location': location,
    'description': description,
    'available': available,
    'archived': archived,
    if (imageUrl != null) 'imageUrl': imageUrl,
  };
}

int? parseDecimal(String input, int places) {
  final parts = input.trim().split('.');
  if (parts.length > 2 || !RegExp(r'^[0-9]{1,6}$').hasMatch(parts.first)) {
    return null;
  }
  final fraction = parts.length == 2 ? parts.last : '';
  if (fraction.length > places || !RegExp(r'^[0-9]*$').hasMatch(fraction)) {
    return null;
  }
  return int.parse(parts.first + fraction.padRight(places, '0'));
}

String decimalText(int value, int places) {
  final digits = value.toString().padLeft(places + 1, '0');
  final integerEnd = digits.length - places;
  final fraction = digits
      .substring(integerEnd)
      .replaceFirst(RegExp(r'0+$'), '');
  return fraction.isEmpty
      ? digits.substring(0, integerEnd)
      : '${digits.substring(0, integerEnd)}.$fraction';
}

class ProductService {
  ProductService(this._firestore, this._auth);

  static ProductService get instance =>
      ProductService(FirebaseFirestore.instance, FirebaseAuth.instance);

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  CollectionReference<Map<String, dynamic>> get _products =>
      _firestore.collection('products');
  String get currentUid => _auth.currentUser!.uid;
  String newId() => _products.doc().id;

  Stream<List<Product>> watchOwn() =>
      _watch(_products.where('ownerUid', isEqualTo: currentUid));

  Stream<List<Product>> watchMarketplace() =>
      _watch(_products.where('archived', isEqualTo: false));

  Stream<List<Product>> _watch(Query<Map<String, dynamic>> query) {
    return query.snapshots().map((snapshot) {
      final products = snapshot.docs
          .map(Product.fromDocument)
          .where((product) => !product.archived)
          .toList();
      products.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
      return products;
    });
  }

  Stream<Product?> watchProduct(String id) => _products
      .doc(id)
      .snapshots()
      .map(
        (snapshot) => snapshot.exists ? Product.fromDocument(snapshot) : null,
      );

  Future<void> save(Product product, {required Product? original}) {
    if (currentUid != product.ownerUid) {
      throw StateError('Product owner changed');
    }
    final document = _products.doc(product.id);
    final uid = product.ownerUid;
    final publicProfile = _firestore.collection('farmerProfiles').doc(uid);
    final profile = _firestore.collection('users').doc(uid);
    return _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(document);
      if (original == null) {
        if (snapshot.exists) {
          if (Product.fromDocument(snapshot).hasSameListing(product)) {
            return;
          }
          throw StateError('Product already exists');
        }
        final publicSnapshot = await transaction.get(publicProfile);
        if (!publicSnapshot.exists) {
          final owner = (await transaction.get(profile)).data()!;
          transaction.set(publicProfile, {
            'fullName': owner['fullName'] ?? owner['name'],
            'district': owner['district'] ?? product.district,
            'description': '',
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
        transaction.set(document, {
          ...product.toFields(),
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        return;
      }
      if (!snapshot.exists) throw StateError('Product no longer exists');
      final stored = Product.fromDocument(snapshot);
      if (stored.ownerUid != currentUid || stored.archived) {
        throw StateError('Product changed. Reopen it and try again.');
      }
      if (stored.hasSameListing(product)) return;
      if (!stored.hasSameListing(original)) {
        throw StateError('Product changed. Reopen it and try again.');
      }
      transaction.update(document, {
        ...product.toFields(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> archive(Product product) {
    if (currentUid != product.ownerUid) {
      throw StateError('Product owner changed');
    }
    return _products.doc(product.id).update({
      'archived': true,
      'available': false,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}

List<Product> filterProducts(
  Iterable<Product> products, {
  required String search,
  ProductCategory? category,
  ProductUnit? unit,
  String? district,
  int? minPrice,
  int? maxPrice,
  int? minQuantity,
  bool onlyAvailable = true,
  bool preferDistrict = false,
}) {
  final query = search.trim().toLowerCase();
  final matches = products
      .where(
        (product) =>
            product.name.toLowerCase().contains(query) &&
            (category == null || product.category == category) &&
            (preferDistrict ||
                district == null ||
                product.district == district) &&
            (!onlyAvailable || product.inStock) &&
            (unit == null || product.unit == unit) &&
            (minPrice == null || product.priceCents >= minPrice) &&
            (maxPrice == null || product.priceCents <= maxPrice) &&
            (minQuantity == null || product.quantityMilli >= minQuantity),
      )
      .toList();
  if (preferDistrict) {
    matches.sort((a, b) {
      final aPreferred = a.district == district;
      final bPreferred = b.district == district;
      if (aPreferred != bPreferred) return aPreferred ? -1 : 1;
      final priceOrder = a.priceCents.compareTo(b.priceCents);
      return priceOrder == 0 ? a.name.compareTo(b.name) : priceOrder;
    });
  }
  return matches;
}
