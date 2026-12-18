import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../routes/app_routes.dart';
import '../services/market_price_service.dart';
import '../services/product_service.dart';
import '../widgets/app_background.dart';
import '../widgets/farmer_dashboard_card.dart';
import '../widgets/farmer_welcome_banner.dart';
import 'product_widgets.dart';

const _marketGreen = Color(0xFF247A3D);
const _marketBackground = Color(0xFFF5F9F3);

String _unit(AppLocalizations l10n, ProductUnit unit) => switch (unit) {
  ProductUnit.kg => l10n.marketUnitKg,
  ProductUnit.gram => l10n.marketUnitGram,
  ProductUnit.litre => l10n.marketUnitLitre,
  ProductUnit.piece => l10n.marketUnitPiece,
};

String _kind(AppLocalizations l10n, MarketPriceKind kind) => switch (kind) {
  MarketPriceKind.wholesale => l10n.marketWholesale,
  MarketPriceKind.retail => l10n.marketRetail,
};

String _money(BuildContext context, int cents) =>
    'LKR ${NumberFormat('#,##0.00', Localizations.localeOf(context).languageCode).format(cents / 100)}';

String _price(
  BuildContext context,
  MarketObservation observation,
  ProductUnit unit,
) {
  final low = _money(context, observation.lowCents);
  final value = observation.lowCents == observation.highCents
      ? low
      : '$low – ${_money(context, observation.highCents)}';
  return '$value / ${_unit(AppLocalizations.of(context)!, unit)}';
}

String _date(BuildContext context, DateTime date) => DateFormat(
  'dd MMM y',
  AppLocalizations.of(context)!.localeName,
).format(date);

String _comparisonMoney(BuildContext context, int cents) {
  final l10n = AppLocalizations.of(context)!;
  return l10n.marketRupees(
    NumberFormat(
      cents % 100 == 0 ? '#,##0' : '#,##0.00',
      l10n.localeName,
    ).format(cents / 100),
  );
}

String _amount(BuildContext context, MarketObservation observation) {
  final low = _comparisonMoney(context, observation.lowCents);
  return observation.lowCents == observation.highCents
      ? low
      : '$low \u2013 ${_comparisonMoney(context, observation.highCents)}';
}

void _openSeries(
  BuildContext context,
  MarketSeries series,
  MarketPrices prices,
) {
  Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => MarketPriceDetailsScreen(series: series, prices: prices),
    ),
  );
}

int _compareSeries(MarketSeries a, MarketSeries b, String locale) {
  final name = a.product.name(locale).compareTo(b.product.name(locale));
  if (name != 0) return name;
  return b.current.date.compareTo(a.current.date);
}

AppBar _marketHeader(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  return AppBar(
    centerTitle: true,
    toolbarHeight: math.max(
      56,
      MediaQuery.textScalerOf(context).scale(24) + 16,
    ),
    backgroundColor: const Color(0xFFF7FAF1),
    foregroundColor: farmerDarkGreen,
    surfaceTintColor: Colors.transparent,
    scrolledUnderElevation: 0,
    title: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        const GoviHubLeafMark(),
        Flexible(
          child: Text(
            l10n.appTitle,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
          ),
        ),
      ],
    ),
  );
}

class MarketProductImage extends StatelessWidget {
  const MarketProductImage({
    super.key,
    required this.productId,
    required this.size,
  });

  final String productId;
  final double size;

  static const _photos = {
    'tomato': 'assets/images/market/tomato.png',
    'carrot': 'assets/images/market/carrot.png',
    'cabbage': 'assets/images/market/cabbage.png',
    'beans': 'assets/images/market/beans.png',
  };

  @override
  Widget build(BuildContext context) {
    final path = _photos[productId];
    final fallback = DecoratedBox(
      decoration: BoxDecoration(
        color: farmerLightGreen,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(Icons.eco_outlined, color: farmerGreen, size: size * .55),
    );
    return SizedBox.square(
      dimension: size,
      child: path == null
          ? fallback
          : Image.asset(
              path,
              fit: BoxFit.contain,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => fallback,
            ),
    );
  }
}

class _PriceChange extends StatelessWidget {
  const _PriceChange(this.series, {this.compact = false});
  final MarketSeries series;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final change = series.change;
    if (change == null) return Text(l10n.marketNoPrevious);
    final (icon, color, name) = switch (change.sign) {
      1 => (Icons.arrow_upward, _marketGreen, l10n.marketPriceIncrease),
      -1 => (
        Icons.arrow_downward,
        const Color(0xFFB3261E),
        l10n.marketPriceDecrease,
      ),
      _ => (
        Icons.horizontal_rule,
        const Color(0xFF555555),
        l10n.marketNoChange,
      ),
    };
    final percentage = NumberFormat.decimalPercentPattern(
      locale: Localizations.localeOf(context).languageCode,
      decimalDigits: 1,
    ).format(series.percentage!.abs() / 100);
    return Wrap(
      spacing: 5,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Icon(icon, color: color, size: 17),
        Text(
          compact && change != 0
              ? '${change.isNegative ? '−' : '+'}${_money(context, change.abs())}'
              : '$name · ${_money(context, change.abs())} ($percentage)',
          style: TextStyle(color: color, fontSize: compact ? 12 : null),
        ),
      ],
    );
  }
}

class PriceChangeBadge extends StatelessWidget {
  const PriceChangeBadge(
    this.series, {
    super.key,
    this.compact = false,
    this.withUnit = false,
  });

  final MarketSeries series;
  final bool compact;
  final bool withUnit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final change = series.change;
    final (icon, foreground, background) = switch (change?.sign) {
      1 => (
        Icons.arrow_upward,
        const Color(0xFF185A2B),
        const Color(0xFFD8F0D1),
      ),
      -1 => (
        Icons.arrow_downward,
        const Color(0xFF9B2118),
        const Color(0xFFFCE4DF),
      ),
      0 => (
        Icons.horizontal_rule,
        const Color(0xFF424B48),
        const Color(0xFFF0F2F1),
      ),
      _ => (
        Icons.info_outline,
        const Color(0xFF424B48),
        const Color(0xFFF0F2F1),
      ),
    };
    final money = change == null ? '' : _comparisonMoney(context, change.abs());
    final amount = withUnit
        ? '$money ${l10n.marketPerUnit(_unit(l10n, series.unit))}'
        : money;
    final label = switch (change?.sign) {
      1 => l10n.marketUpBy(amount),
      -1 => l10n.marketDownBy(amount),
      0 => l10n.marketNoChange,
      _ => l10n.marketPreviousUnavailable,
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(compact ? 8 : 13),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 6 : 10,
          vertical: compact ? 2 : 9,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 5,
          children: [
            Icon(icon, color: foreground, size: compact ? 16 : 24),
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: foreground,
                  fontWeight: FontWeight.w800,
                  fontSize: compact ? 13 : 19,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MarketPriceComparisonCard extends StatelessWidget {
  const MarketPriceComparisonCard({
    super.key,
    required this.series,
    required this.onTap,
  });

  final MarketSeries series;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final unit = l10n.marketPerUnit(_unit(l10n, series.unit));
    return FarmerDashboardCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
              final sideBySide = constraints.maxWidth >= 315 * scale;
              final image = MarketProductImage(
                productId: series.product.id,
                size: sideBySide ? 88 : 76,
              );
              final title = Text(
                series.product.name(l10n.localeName),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: farmerText,
                ),
              );
              final prices = _PriceComparisonColumns(
                series: series,
                unit: unit,
              );
              if (sideBySide) {
                return Row(
                  spacing: 9,
                  children: [
                    image,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 8,
                        children: [title, prices],
                      ),
                    ),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  Row(
                    spacing: 9,
                    children: [
                      image,
                      Expanded(child: title),
                    ],
                  ),
                  prices,
                ],
              );
            },
          ),
          Text(
            '${series.market} \u00b7 ${_kind(l10n, series.kind)}',
            style: const TextStyle(fontSize: 14, color: farmerSecondaryText),
          ),
          PriceChangeBadge(series),
        ],
      ),
    );
  }
}

class _PriceComparisonColumns extends StatelessWidget {
  const _PriceComparisonColumns({required this.series, required this.unit});

  final MarketSeries series;
  final String unit;

  @override
  Widget build(BuildContext context) {
    Widget quote(MarketObservation record, bool latest) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(
          _date(context, record.date),
          style: const TextStyle(fontSize: 16, color: farmerSecondaryText),
        ),
        Text(
          _amount(context, record),
          style: TextStyle(
            fontSize: latest ? 27 : 23,
            fontWeight: FontWeight.w900,
            color: farmerText,
            height: 1.12,
          ),
        ),
        Text(unit, style: const TextStyle(fontSize: 16, color: farmerText)),
      ],
    );

    final current = quote(series.current, true);
    final previous = series.previous;
    if (previous == null) return current;
    final earlier = quote(previous, false);
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        if (constraints.maxWidth < 212 * scale) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [current, const Divider(height: 18), earlier],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Expanded(child: current),
            Expanded(
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  border: BorderDirectional(
                    start: BorderSide(color: Color(0xFFD5DED3)),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 8),
                  child: earlier,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _MarketNotice extends StatelessWidget {
  const _MarketNotice({required this.prices, this.observation});

  final MarketPrices prices;
  final MarketObservation? observation;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cached = prices.cached;
    final stale = observation?.isOutdated(DateTime.now()) ?? false;
    if (!prices.isDemo && !cached && !stale) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Wrap(
        spacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (prices.isDemo)
            Chip(
              backgroundColor: const Color(0xFFEAF3AC),
              side: const BorderSide(color: Color(0xFFD6E8D1)),
              avatar: const Icon(
                Icons.history,
                size: 18,
                color: farmerDarkGreen,
              ),
              label: Text(
                l10n.marketDemoData,
                style: const TextStyle(
                  color: farmerDarkGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          if (cached) Text(l10n.marketCached),
          if (stale) Text(l10n.marketStale),
        ],
      ),
    );
  }
}

typedef MarketPricesLoader = Future<MarketPrices> Function({
  required bool refresh,
});

class FarmerMarketPrices extends StatefulWidget {
  const FarmerMarketPrices({super.key, this.loader});

  final MarketPricesLoader? loader;

  @override
  State<FarmerMarketPrices> createState() => _FarmerMarketPricesState();
}

class _FarmerMarketPricesState extends State<FarmerMarketPrices> {
  late var _prices = _load();

  Future<MarketPrices> _load() =>
      widget.loader?.call(refresh: false) ?? MarketPriceService.instance.load();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FarmerSectionHeading(l10n.dailyMarketPrices),
        const SizedBox(height: 8),
        FarmerDashboardCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FutureBuilder(
                future: _prices,
                builder: (context, snapshot) {
                  final prices = snapshot.data;
                  if (snapshot.hasError ||
                      (prices != null && prices.series.isEmpty)) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (prices != null) _MarketNotice(prices: prices),
                        _DashboardMarketMessage(
                          title: l10n.marketUnavailable,
                          detail: l10n.marketUnavailableHint,
                        ),
                      ],
                    );
                  }
                  if (prices == null) {
                    return _DashboardMarketMessage(
                      title: l10n.marketLoading,
                      loading: true,
                    );
                  }
                  final ordered = [...prices.series]
                    ..sort((a, b) {
                      final date = b.current.date.compareTo(a.current.date);
                      return date != 0
                          ? date
                          : a.kind.index.compareTo(b.kind.index);
                    });
                  final byProduct = <String, MarketSeries>{};
                  for (final series in ordered) {
                    byProduct.putIfAbsent(series.product.id, () => series);
                    if (byProduct.length == 5) break;
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _MarketNotice(
                        prices: prices,
                        observation: ordered.first.current,
                      ),
                      for (final series in byProduct.values)
                        _DashboardPriceRow(series: series, prices: prices),
                    ],
                  );
                },
              ),
              const SizedBox(height: 8),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: farmerLightGreen,
                  foregroundColor: farmerDarkGreen,
                  minimumSize: const Size.fromHeight(48),
                  textStyle: const TextStyle(fontWeight: FontWeight.w800),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                ),
                onPressed: () async {
                  await Navigator.pushNamed(context, AppRoutes.marketPrices);
                  if (mounted) {
                    final prices = _load();
                    setState(() {
                      _prices = prices;
                    });
                  }
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        l10n.viewAllPrices,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.chevron_right, size: 18),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DashboardMarketMessage extends StatelessWidget {
  const _DashboardMarketMessage({
    required this.title,
    this.detail,
    this.loading = false,
  });

  final String title;
  final String? detail;
  final bool loading;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 12,
    children: [
      const Icon(Icons.bar_chart_rounded, size: 32, color: farmerGreen),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: farmerText,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
            if (detail case final description?)
              Text(
                description,
                style: const TextStyle(color: farmerSecondaryText),
              ),
            if (loading) const LinearProgressIndicator(color: farmerGreen),
          ],
        ),
      ),
    ],
  );
}

class _DashboardPriceRow extends StatelessWidget {
  const _DashboardPriceRow({required this.series, required this.prices});

  final MarketSeries series;
  final MarketPrices prices;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => _openSeries(context, series, prices),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          spacing: 8,
          children: [
            const Icon(Icons.bar_chart_rounded, size: 20, color: farmerGreen),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        series.product.name(locale),
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        _price(context, series.current, series.unit),
                        style: const TextStyle(
                          color: farmerDarkGreen,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        '${series.market} · ${_kind(l10n, series.kind)} · ${_date(context, series.current.date)}',
                        style: const TextStyle(
                          color: farmerSecondaryText,
                          fontSize: 12,
                        ),
                      ),
                      _PriceChange(series, compact: true),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 18, color: farmerDarkGreen),
          ],
        ),
      ),
    );
  }
}

class MarketPricesScreen extends StatefulWidget {
  const MarketPricesScreen({super.key, this.loader});

  final MarketPricesLoader? loader;

  @override
  State<MarketPricesScreen> createState() => _MarketPricesScreenState();
}

class _MarketPricesScreenState extends State<MarketPricesScreen> {
  late Future<MarketPrices> _prices = _load();
  String _query = '';
  String? _market;
  ProductCategory? _category;
  MarketPriceKind? _type;

  Future<MarketPrices> _load({bool refresh = false}) =>
      widget.loader?.call(refresh: refresh) ??
      MarketPriceService.instance.load(refresh: refresh);

  Future<void> _refresh() async {
    final request = _load(refresh: true);
    setState(() => _prices = request);
    try {
      await request;
    } catch (_) {
      // Keep errors in the same loading and retry UI.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: _marketBackground,
      appBar: _marketHeader(context),
      body: AppBackground(
        child: RefreshIndicator(
          color: farmerGreen,
          onRefresh: _refresh,
          child: FutureBuilder(
            future: _prices,
            builder: (context, snapshot) {
              final prices = snapshot.data;
              final available = prices?.series ?? const <MarketSeries>[];
              final markets =
                  available.map((row) => row.market).toSet().toList()..sort();
              final selectedMarket = markets.contains(_market) || _market == ''
                  ? _market!
                  : (markets.length == 1 ? markets.single : '');
              final marketRows = available.where(
                (row) => selectedMarket.isEmpty || row.market == selectedMarket,
              );
              final type =
                  _type ??
                  (marketRows.any(
                        (row) => row.kind == MarketPriceKind.wholesale,
                      )
                      ? MarketPriceKind.wholesale
                      : MarketPriceKind.retail);
              final typeRows = marketRows.where((row) => row.kind == type);
              final categories = typeRows
                  .map((row) => row.product.category)
                  .toSet();
              final category = categories.contains(_category)
                  ? _category
                  : null;
              final filtered =
                  typeRows
                      .where(
                        (row) =>
                            (category == null ||
                                row.product.category == category) &&
                            row.product.lookupTerms.any(
                              (name) =>
                                  normalizeMarketName(name).contains(_query),
                            ),
                      )
                      .toList()
                    ..sort((a, b) => _compareSeries(a, b, l10n.localeName));
              return CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 10,
                        children: [
                          Text(
                            l10n.dailyMarketPrices,
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                              color: farmerDarkGreen,
                            ),
                          ),
                          if (snapshot.hasError) ...[
                            FarmerDashboardCard(
                              child: Text(l10n.marketLoadError),
                            ),
                            TextButton(
                              onPressed: _refresh,
                              child: Text(l10n.marketRetry),
                            ),
                          ] else if (prices == null)
                            const LinearProgressIndicator(color: farmerGreen)
                          else ...[
                            if (available.isEmpty) ...[
                              if (prices.isDemo || prices.cached)
                                _MarketNotice(prices: prices),
                              FarmerDashboardCard(
                                child: Text(l10n.marketUnavailable),
                              ),
                            ] else ...[
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  final picker = _MarketMenu<String>(
                                    label: l10n.marketLabel,
                                    value: selectedMarket,
                                    values: ['', ...markets],
                                    icon: Icons.place_outlined,
                                    name: (market) => market.isEmpty
                                        ? l10n.marketAllMarkets
                                        : market,
                                    onSelected: (market) =>
                                        setState(() => _market = market),
                                  );
                                  if (!prices.isDemo && !prices.cached) {
                                    return picker;
                                  }
                                  final notice = _MarketNotice(prices: prices);
                                  if (prices.cached ||
                                      constraints.maxWidth <
                                          340 *
                                              MediaQuery.textScalerOf(context)
                                                  .scale(16) /
                                              16) {
                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [notice, picker],
                                    );
                                  }
                                  return Row(
                                    spacing: 10,
                                    children: [
                                      Flexible(child: notice),
                                      Expanded(child: picker),
                                    ],
                                  );
                                },
                              ),
                              _PriceTypeSelector(
                                type: type,
                                onSelected: (kind) =>
                                    setState(() => _type = kind),
                              ),
                              FarmerDashboardCard(
                                padding: EdgeInsets.zero,
                                child: TextField(
                                  decoration: InputDecoration(
                                    hintText: l10n.marketSearch,
                                    prefixIcon: const Icon(
                                      Icons.search,
                                      color: farmerGreen,
                                    ),
                                    enabledBorder: InputBorder.none,
                                    border: InputBorder.none,
                                    filled: false,
                                  ),
                                  style: const TextStyle(fontSize: 16),
                                  onChanged: (value) => setState(
                                    () => _query = normalizeMarketName(value),
                                  ),
                                ),
                              ),
                              if (categories.length > 1)
                                Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: _MarketMenu<ProductCategory?>(
                                    label: l10n.category,
                                    value: category,
                                    values: [
                                      null,
                                      ...ProductCategory.values.where(
                                        categories.contains,
                                      ),
                                    ],
                                    icon: Icons.filter_list,
                                    name: (value) => value == null
                                        ? l10n.marketAllCategories
                                        : categoryLabel(l10n, value),
                                    onSelected: (value) =>
                                        setState(() => _category = value),
                                  ),
                                ),
                              if (filtered.isEmpty)
                                FarmerDashboardCard(
                                  child: Text(l10n.marketNoResults),
                                ),
                            ],
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (prices != null && !snapshot.hasError)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      sliver: SliverList.builder(
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final series = filtered[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 11),
                            child: MarketPriceComparisonCard(
                              series: series,
                              onTap: () => _openSeries(context, series, prices),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _MarketMenu<T> extends StatelessWidget {
  const _MarketMenu({
    required this.label,
    required this.value,
    required this.values,
    required this.icon,
    required this.name,
    required this.onSelected,
  });

  final String label;
  final T value;
  final List<T> values;
  final IconData icon;
  final String Function(T) name;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => FarmerDashboardCard(
    padding: EdgeInsets.zero,
    child: PopupMenuButton<int>(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      tooltip: label,
      initialValue: values.indexOf(value),
      onSelected: (index) => onSelected(values[index]),
      itemBuilder: (_) => [
        for (var i = 0; i < values.length; i++)
          PopupMenuItem(value: i, child: Text(name(values[i]))),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        child: Row(
          spacing: 8,
          children: [
            Icon(icon, color: farmerDarkGreen),
            Expanded(
              child: Text(
                name(value),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: farmerText,
                ),
              ),
            ),
            const Icon(Icons.keyboard_arrow_down, color: farmerDarkGreen),
          ],
        ),
      ),
    ),
  );
}

class _PriceTypeSelector extends StatelessWidget {
  const _PriceTypeSelector({required this.type, required this.onSelected});

  final MarketPriceKind type;
  final ValueChanged<MarketPriceKind> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FarmerDashboardCard(
      padding: const EdgeInsets.all(3),
      child: Row(
        children: [
          for (final option in MarketPriceKind.values)
            Expanded(
              child: Semantics(
                selected: type == option,
                child: TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: type == option
                        ? farmerDarkGreen
                        : Colors.white,
                    foregroundColor: type == option
                        ? Colors.white
                        : farmerDarkGreen,
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 8,
                    ),
                    textStyle: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => onSelected(option),
                  child: Text(
                    option == MarketPriceKind.wholesale
                        ? l10n.marketWholesaleTab
                        : l10n.marketRetailTab,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class MarketPriceDetailsScreen extends StatelessWidget {
  const MarketPriceDetailsScreen({
    super.key,
    required this.series,
    required this.prices,
  });

  final MarketSeries series;
  final MarketPrices prices;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final latest = series.current;
    final previous = series.previous;
    final week = series.week.toList();
    final highest = week
        .map((item) => item.highCents)
        .reduce((a, b) => a > b ? a : b);
    final lowest = week
        .map((item) => item.lowCents)
        .reduce((a, b) => a < b ? a : b);
    final total = week.fold(0, (sum, item) => sum + item.midpointCents);
    final average = (total / week.length).round();
    return Scaffold(
      backgroundColor: _marketBackground,
      appBar: AppBar(title: Text(series.product.name(l10n.localeName))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _MarketNotice(prices: prices, observation: latest),
          Text(series.market, style: Theme.of(context).textTheme.titleLarge),
          Text('${series.district} · ${_kind(l10n, series.kind)}'),
          const SizedBox(height: 12),
          Text(l10n.marketCurrentPrice),
          Text(
            _price(context, latest, series.unit),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          Text('${l10n.marketReported} ${_date(context, latest.date)}'),
          if (previous != null)
            Text(
              '${l10n.marketPreviousPrice} · ${_price(context, previous, series.unit)} '
              '(${_date(context, previous.date)})',
            ),
          _PriceChange(series),
          const SizedBox(height: 20),
          Text(
            l10n.marketPriceHistory,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          _PriceChart(series: series, scale: highest),
          Text(l10n.marketChartExplanation),
          const SizedBox(height: 12),
          Text('${l10n.marketHighest} · ${_money(context, highest)}'),
          Text('${l10n.marketLowest} · ${_money(context, lowest)}'),
          Text('${l10n.marketAverage} · ${_money(context, average)}'),
          const SizedBox(height: 20),
          Text('${l10n.marketSource} · ${series.source}'),
          Text('${l10n.marketPublished} ${_date(context, latest.published)}'),
          SelectableText(latest.url.toString()),
        ],
      ),
    );
  }
}

class _PriceChart extends StatelessWidget {
  const _PriceChart({required this.series, required this.scale});

  final MarketSeries series;
  final int scale;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final byDate = {for (final value in series.week) value.date: value};
    final shortDate = DateFormat.Md(l10n.localeName);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            for (var offset = 0; offset < 7; offset++)
              Expanded(
                child: _bar(
                  context,
                  series.weekStart.add(Duration(days: offset)),
                  byDate,
                  shortDate,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _bar(
    BuildContext context,
    DateTime date,
    Map<DateTime, MarketObservation> byDate,
    DateFormat shortDate,
  ) {
    final sample = byDate[date];
    final caption = shortDate.format(date);
    return Column(
      children: [
        SizedBox(
          height: 100,
          child: sample == null
              ? null
              : Align(
                  alignment: Alignment.bottomCenter,
                  child: Tooltip(
                    message:
                        '$caption · ${_price(context, sample, series.unit)}',
                    child: Container(
                      width: 16,
                      height: 100 * sample.midpointCents / scale,
                      decoration: BoxDecoration(
                        color: _marketGreen,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                      ),
                    ),
                  ),
                ),
        ),
        const Divider(height: 1),
        FittedBox(fit: BoxFit.scaleDown, child: Text(caption)),
      ],
    );
  }
}

class ProductMarketReference extends StatefulWidget {
  const ProductMarketReference({
    super.key,
    required this.name,
    required this.unit,
    required this.district,
  });

  final TextEditingController name;
  final ProductUnit unit;
  final String? district;

  @override
  State<ProductMarketReference> createState() => _ProductMarketReferenceState();
}

class _ProductMarketReferenceState extends State<ProductMarketReference> {
  Future<MarketPrices>? _prices;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ValueListenableBuilder(
      valueListenable: widget.name,
      builder: (context, value, _) {
        if (value.text.trim().isEmpty) return const SizedBox.shrink();
        return FutureBuilder(
          future: MarketCatalog.loaded,
          builder: (context, catalog) {
            final product = catalog.data?.match(value.text);
            if (product == null) return const SizedBox.shrink();
            return FutureBuilder(
              future: _prices ??= MarketPriceService.instance.load(),
              builder: (context, snapshot) {
                final dataset = snapshot.data;
                final series = dataset == null
                    ? null
                    : referencePrice(
                        dataset.series,
                        product,
                        widget.unit,
                        widget.district,
                      );
                return Card(
                  child: ListTile(
                    title: Text(l10n.marketReferencePrice),
                    subtitle: series == null
                        ? Text(
                            snapshot.connectionState == ConnectionState.waiting
                                ? l10n.marketLoading
                                : l10n.marketUnavailable,
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _price(context, series.current, series.unit),
                              ),
                              Text(
                                '${series.market} · ${_kind(l10n, series.kind)}',
                              ),
                              Text(
                                '${l10n.marketReported} ${_date(context, series.current.date)}',
                              ),
                              Text('${l10n.marketSource} · ${series.source}'),
                              _MarketNotice(
                                prices: dataset!,
                                observation: series.current,
                              ),
                            ],
                          ),
                    onTap: series == null
                        ? null
                        : () => _openSeries(context, series, dataset!),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
