import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../routes/app_routes.dart';
import '../services/market_price_service.dart';
import '../services/product_service.dart';
import '../widgets/farmer_dashboard_card.dart';
import 'product_widgets.dart';

const _marketGreen = Color(0xFF247A3D);
const _marketBackground = Color(0xFFF5F8F3);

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

String _date(BuildContext context, DateTime date) =>
    MaterialLocalizations.of(context).formatCompactDate(date);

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
              backgroundColor: farmerLightGreen,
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

class _PriceCard extends StatelessWidget {
  const _PriceCard({required this.series, required this.prices});

  final MarketSeries series;
  final MarketPrices prices;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        title: Text(
          series.product.name(lang),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_price(context, series.current, series.unit)),
            Text(
              '${series.market} · ${series.district} · ${_kind(l10n, series.kind)}',
            ),
            Text('${l10n.marketSource} · ${series.source}'),
            Text(
              '${l10n.marketReported} ${_date(context, series.current.date)}'
              '${series.current.isOutdated(DateTime.now()) ? ' · ${l10n.marketStale}' : ''}',
            ),
            _PriceChange(series),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _openSeries(context, series, prices),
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
      // The builder shows the error and retry action.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: _marketBackground,
      appBar: AppBar(title: Text(l10n.dailyMarketPrices)),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder(
          future: _prices,
          builder: (context, snapshot) {
            final prices = snapshot.data;
            if (prices == null || snapshot.hasError) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                children: [
                  if (snapshot.hasError) ...[
                    Text(l10n.marketLoadError),
                    TextButton(
                      onPressed: _refresh,
                      child: Text(l10n.marketRetry),
                    ),
                  ] else
                    const LinearProgressIndicator(),
                ],
              );
            }
            final markets =
                prices.series.map((row) => row.market).toSet().toList()..sort();
            final chosenMarket = markets.contains(_market) ? _market : null;
            final categories = prices.series
                .map((row) => row.product.category)
                .toSet();
            final kinds = prices.series.map((row) => row.kind).toSet();
            final category = categories.contains(_category) ? _category : null;
            final kind = kinds.contains(_type) ? _type : null;
            final filtered = prices.series
                .where(
                  (row) =>
                      (chosenMarket == null || row.market == chosenMarket) &&
                      (category == null || row.product.category == category) &&
                      (kind == null || row.kind == kind) &&
                      row.product.lookupTerms.any(
                        (name) => normalizeMarketName(name).contains(_query),
                      ),
                )
                .toList();
            return CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _MarketNotice(prices: prices),
                        if (prices.updatedAt case final updatedAt?)
                          Text(
                            '${l10n.marketLastUpdated} '
                            '${DateFormat.yMMMd(l10n.localeName).add_jm().format(updatedAt.toUtc().add(const Duration(hours: 5, minutes: 30)))} '
                            '(UTC+05:30)',
                          ),
                        if (prices.series.isEmpty)
                          Text(l10n.marketUnavailable)
                        else ...[
                          TextField(
                            decoration: InputDecoration(
                              labelText: l10n.marketSearch,
                              prefixIcon: const Icon(Icons.search),
                            ),
                            onChanged: (value) => setState(
                              () => _query = normalizeMarketName(value),
                            ),
                          ),
                          DropdownButton<String>(
                            value: chosenMarket,
                            isExpanded: true,
                            hint: Text(l10n.marketAllMarkets),
                            items: [
                              DropdownMenuItem(
                                value: null,
                                child: Text(l10n.marketAllMarkets),
                              ),
                              for (final market in markets)
                                DropdownMenuItem(
                                  value: market,
                                  child: Text(market),
                                ),
                            ],
                            onChanged: (value) =>
                                setState(() => _market = value),
                          ),
                          DropdownButton<ProductCategory>(
                            value: category,
                            isExpanded: true,
                            hint: Text(l10n.marketAllCategories),
                            items: [
                              DropdownMenuItem(
                                value: null,
                                child: Text(l10n.marketAllCategories),
                              ),
                              for (final option in ProductCategory.values.where(
                                categories.contains,
                              ))
                                DropdownMenuItem(
                                  value: option,
                                  child: Text(categoryLabel(l10n, option)),
                                ),
                            ],
                            onChanged: (value) =>
                                setState(() => _category = value),
                          ),
                          if (kinds.length > 1)
                            DropdownButton<MarketPriceKind>(
                              value: kind,
                              isExpanded: true,
                              hint: Text(l10n.marketAllKinds),
                              items: [
                                DropdownMenuItem(
                                  value: null,
                                  child: Text(l10n.marketAllKinds),
                                ),
                                for (final option
                                    in MarketPriceKind.values.where(
                                      kinds.contains,
                                    ))
                                  DropdownMenuItem(
                                    value: option,
                                    child: Text(_kind(l10n, option)),
                                  ),
                              ],
                              onChanged: (value) =>
                                  setState(() => _type = value),
                            ),
                          if (filtered.isEmpty) Text(l10n.marketNoResults),
                        ],
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  sliver: SliverList.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, index) =>
                        _PriceCard(series: filtered[index], prices: prices),
                  ),
                ),
              ],
            );
          },
        ),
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
