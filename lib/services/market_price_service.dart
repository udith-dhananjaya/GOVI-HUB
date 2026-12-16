import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'product_service.dart';

DateTime colomboDate(DateTime instant) {
  final local = instant.toUtc().add(const Duration(hours: 5, minutes: 30));
  return DateTime.utc(local.year, local.month, local.day);
}

DateTime _reportDate(String value) {
  final parsed = DateTime.parse('${value}T00:00:00Z');
  if (parsed.toIso8601String().substring(0, 10) != value) {
    throw const FormatException('Invalid market date');
  }
  return parsed;
}

String normalizeMarketName(String value) =>
    value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

class MarketProduct {
  const MarketProduct(this.id, this.category, this.names, this.aliases);

  final String id;
  final ProductCategory category;
  final Map<String, String> names;
  final List<String> aliases;

  String name(String language) => names[language] ?? names['en']!;
  Iterable<String> get lookupTerms => [...names.values, ...aliases];
}

class MarketCatalog {
  MarketCatalog.fromJson(String input)
    : products = {
        for (final row in (jsonDecode(input) as List).cast<Map>())
          row['id'] as String: MarketProduct(
            row['id'] as String,
            ProductCategory.values.byName(row['category'] as String),
            (row['names'] as Map).cast<String, String>(),
            (row['aliases'] as List).cast<String>(),
          ),
      };

  final Map<String, MarketProduct> products;

  late final _aliases = {
    for (final product in products.values)
      for (final alias in product.lookupTerms)
        normalizeMarketName(alias): product,
  };

  MarketProduct? match(String name) => _aliases[normalizeMarketName(name)];

  static final Future<MarketCatalog> loaded = rootBundle
      .loadString('assets/market_products.json')
      .then(MarketCatalog.fromJson);
}

enum MarketPriceKind { wholesale, retail }

class MarketObservation {
  const MarketObservation({
    required this.date,
    required this.published,
    required this.lowCents,
    required this.highCents,
    required this.url,
  });

  factory MarketObservation.fromMap(Map data) {
    final low = data['low'] as int;
    final high = data['high'] as int;
    final reported = _reportDate(data['date'] as String);
    final published = _reportDate(data['published'] as String);
    final url = Uri.parse(data['url'] as String);
    if (low <= 0 ||
        high < low ||
        published.isBefore(reported) ||
        url.scheme != 'https' ||
        url.host.isEmpty) {
      throw const FormatException('Invalid market observation');
    }
    return MarketObservation(
      date: reported,
      published: published,
      lowCents: low,
      highCents: high,
      url: url,
    );
  }

  final DateTime date;
  final DateTime published;
  final int lowCents;
  final int highCents;
  final Uri url;

  int get midpointCents => (lowCents + highCents + 1) ~/ 2;
  bool isOutdated(DateTime now) => date.isBefore(colomboDate(now));
}

int? priceChangeCents(int currentCents, int? previousCents) =>
    previousCents == null || previousCents <= 0
    ? null
    : currentCents - previousCents;

double? priceChangePercentage(int currentCents, int? previousCents) {
  final change = priceChangeCents(currentCents, previousCents);
  return change == null ? null : 100 * change / previousCents!;
}

class MarketSeries {
  MarketSeries.fromMap(Map data, this.product)
    : market = data['market'] as String,
      district = data['district'] as String,
      source = data['source'] as String,
      unit = ProductUnit.values.byName(data['unit'] as String),
      kind = MarketPriceKind.values.byName(data['kind'] as String),
      history = List<MarketObservation>.unmodifiable(
        (data['history'] as List).cast<Map>().map(MarketObservation.fromMap),
      ) {
    if (history.isEmpty ||
        history.length > 7 ||
        market.isEmpty ||
        district.isEmpty ||
        source.isEmpty ||
        [
          for (var index = 1; index < history.length; index++)
            history[index].date.isBefore(history[index - 1].date),
        ].contains(false)) {
      throw const FormatException('Invalid market history');
    }
  }

  final MarketProduct product;
  final String market;
  final String district;
  final String source;
  final ProductUnit unit;
  final MarketPriceKind kind;
  final List<MarketObservation> history;

  MarketObservation get current => history.first;
  MarketObservation? get previous => history.length > 1 ? history[1] : null;
  int? get change =>
      priceChangeCents(current.midpointCents, previous?.midpointCents);
  double? get percentage =>
      priceChangePercentage(current.midpointCents, previous?.midpointCents);
  DateTime get weekStart => current.date.subtract(const Duration(days: 6));
  Iterable<MarketObservation> get week =>
      history.where((sample) => !sample.date.isBefore(weekStart));
}

MarketSeries? referencePrice(
  Iterable<MarketSeries> prices,
  MarketProduct product,
  ProductUnit unit,
  String? district,
) {
  final candidates = prices
      .where((row) => row.product.id == product.id && row.unit == unit)
      .toList();
  candidates.sort((a, b) {
    final date = b.current.date.compareTo(a.current.date);
    if (date != 0) return date;
    final aLocal = a.district == district;
    final bLocal = b.district == district;
    if (aLocal != bLocal) return aLocal ? -1 : 1;
    final kind = a.kind.index.compareTo(b.kind.index);
    return kind == 0 ? a.market.compareTo(b.market) : kind;
  });
  return candidates.firstOrNull;
}

class MarketPrices {
  const MarketPrices(
    this.series, {
    required this.cached,
    this.updatedAt,
    this.isDemo = false,
  });

  factory MarketPrices.fromDemo(String encoded, MarketCatalog catalog) {
    if (encoded.length > 100000) {
      throw const FormatException('Market demo is too large');
    }
    final decoded = jsonDecode(utf8.decode(base64Decode(encoded)));
    if (decoded is! Map<String, dynamic> || decoded['schema'] != 1) {
      throw const FormatException('Invalid market demo schema');
    }
    final rows = decoded['series'];
    if (rows is! List || rows.isEmpty || rows.length > 400) {
      throw const FormatException('Invalid market demo series');
    }
    final identities =
        <(String, String, String, String, ProductUnit, MarketPriceKind)>{};
    final series = <MarketSeries>[];
    for (final row in rows) {
      if (row is! Map<String, dynamic>) {
        throw const FormatException('Invalid market demo record');
      }
      final product = catalog.products[row['productId']];
      if (product == null) {
        throw const FormatException('Unknown market demo commodity');
      }
      final item = MarketSeries.fromMap(row, product);
      if (!identities.add((
        product.id,
        item.market,
        item.district,
        item.source,
        item.unit,
        item.kind,
      ))) {
        throw const FormatException('Duplicate market demo series');
      }
      series.add(item);
    }
    return MarketPrices(List.unmodifiable(series), cached: false, isDemo: true);
  }

  final List<MarketSeries> series;
  final bool cached;
  final DateTime? updatedAt;
  final bool isDemo;
}

class MarketPriceService {
  MarketPriceService();

  static final instance = MarketPriceService();

  Future<MarketPrices>? _loading;
  MarketPrices? _latest;
  DateTime? _loadedAt;

  Future<MarketPrices> load({bool refresh = false}) {
    final pending = _loading;
    if (pending != null) return pending;
    final previous = _latest;
    if (!refresh &&
        previous != null &&
        DateTime.now().difference(_loadedAt!) < const Duration(minutes: 3)) {
      return Future.value(previous);
    }
    return _loading = _fetch()
        .then((result) {
          _latest = result;
          _loadedAt = DateTime.now();
          return result;
        })
        .whenComplete(() => _loading = null);
  }

  Future<MarketPrices> _fetch() async {
    const demo = String.fromEnvironment('GOVIHUB_PRICE_DEMO');
    if (kDebugMode && demo.isNotEmpty) {
      final catalog = await MarketCatalog.loaded;
      try {
        return MarketPrices.fromDemo(demo, catalog);
      } on FormatException {
        return const MarketPrices([], cached: false, isDemo: true);
      } on TypeError {
        return const MarketPrices([], cached: false, isDemo: true);
      } on ArgumentError {
        return const MarketPrices([], cached: false, isDemo: true);
      }
    }
    final document = FirebaseFirestore.instance.doc('marketPrices/latest');
    try {
      final snapshot = await document
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 8));
      return await _decode(snapshot, cached: false);
    } on TimeoutException {
      return _readCache(document);
    } on FirebaseException catch (error) {
      if (error.code != 'unavailable' && error.code != 'deadline-exceeded') {
        rethrow;
      }
      return _readCache(document);
    }
  }

  Future<MarketPrices> _readCache(
    DocumentReference<Map<String, dynamic>> document,
  ) async {
    try {
      final snapshot = await document.get(
        const GetOptions(source: Source.cache),
      );
      if (snapshot.exists) return await _decode(snapshot, cached: true);
    } on FirebaseException catch (error) {
      if (!{
        'unavailable',
        'not-found',
        'deadline-exceeded',
      }.contains(error.code)) {
        rethrow;
      }
    }
    return MarketPrices(
      _latest?.series ?? const [],
      cached: true,
      updatedAt: _latest?.updatedAt,
    );
  }

  Future<MarketPrices> _decode(
    DocumentSnapshot<Map<String, dynamic>> snapshot, {
    required bool cached,
  }) async {
    final data = snapshot.data();
    if (data == null) return MarketPrices(const [], cached: cached);
    if (data['schema'] != 1) {
      throw const FormatException('Unknown market schema');
    }
    final catalog = await MarketCatalog.loaded;
    final series = <MarketSeries>[];
    for (final row in (data['series'] as List).cast<Map>()) {
      final product = catalog.products[row['productId']];
      if (product != null) series.add(MarketSeries.fromMap(row, product));
    }
    return MarketPrices(
      List.unmodifiable(series),
      cached: cached,
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}
