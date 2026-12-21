import 'package:flutter/material.dart';

import 'telemetry_datasets.dart';
import 'telemetry_sections.dart';

class TableTip {
  const TableTip(this.title, this.lines, {this.subtitle});

  final String title;
  final String? subtitle;
  final List<String> lines;

  factory TableTip.fromRows(
    String title,
    List<String> headers,
    List<List<String>> rows, {
    String? subtitle,
    int max = 3,
  }) {
    final safeMax = max < 1 ? 1 : max;
    return TableTip(
      title,
      [
        for (final r in rows.take(safeMax))
          if (r.length < 2)
            r.join()
          else
            '${r[0]}: ${[
              for (var i = 1; i < r.length; i++)
                '${i < headers.length ? '${headers[i]} ' : ''}${r[i]}'.trim(),
            ].join(', ')}',
        if (rows.length > safeMax) '+ ${rows.length - safeMax} more rows in the table',
      ],
      subtitle: subtitle,
    );
  }
}

class StickyTooltipController {
  final ValueNotifier<TableTip?> _tip = ValueNotifier<TableTip?>(null);

  ValueNotifier<TableTip?> get notifier => _tip;
  TableTip? get current => _tip.value;

  void show(TableTip tip) {
    _tip.value = tip;
  }

  void closeByX() {
    _tip.value = null;
  }

  void dispose() {
    _tip.dispose();
  }
}

class ManualCloseTooltipCard extends StatelessWidget {
  const ManualCloseTooltipCard({
    super.key,
    required this.controller,
    this.child,
    this.maxWidth = 340,
  });

  final StickyTooltipController controller;
  final Widget? child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TableTip?>(
      valueListenable: controller._tip,
      builder: (context, tip, _) {
        if (tip == null) {
          return child ?? const SizedBox.shrink();
        }
        final theme = Theme.of(context);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            if (child != null) child!,
            const Positioned.fill(
              child: IgnorePointer(
                ignoring: true,
                child: SizedBox.shrink(),
              ),
            ),
            Material(
              elevation: 8,
              borderRadius: BorderRadius.circular(12),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: theme.colorScheme.outlineVariant,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                tip.title,
                                style: theme.textTheme.titleSmall,
                              ),
                            ),
                            IconButton(
                              key: const ValueKey('tooltip_close_x'),
                              icon: const Icon(Icons.close, size: 18),
                              tooltip: 'Close',
                              visualDensity: VisualDensity.compact,
                              onPressed: controller.closeByX,
                            ),
                          ],
                        ),
                        if (tip.subtitle != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Text(
                              tip.subtitle!,
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        for (final line in tip.lines)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 2),
                            child: Text(
                              line,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

TableTip _fallbackTip(String title, Object error) => TableTip(
      title,
      ['Unavailable (${error.runtimeType})'],
    );

TableTip _guardTip(String title, TableTip Function() builder) {
  try {
    return builder();
  } catch (e) {
    return _fallbackTip(title, e);
  }
}

String _sg(double v, int d) => (v >= 0 ? '+' : '') + v.toStringAsFixed(d);
String _status(double v) => v > 0.015 ? 'wet' : (v < -0.015 ? 'dry' : 'normal');

TableTip precipitationYearsTip() => _guardTip('Precipitation years', () {
      final e = precipitationAnomalyByYear.entries.toList();
      if (e.isEmpty) return const TableTip('Precipitation years', ['No data']);
      final last = e.last;
      final wet = e.reduce((a, b) => a.value >= b.value ? a : b);
      final dry = e.reduce((a, b) => a.value <= b.value ? a : b);
      final mean = globalMeanPrecipitation == 0 ? 1.0 : globalMeanPrecipitation;
      return TableTip(
        'Latest: ${last.key}',
        [
          '${last.key}: ${_sg(last.value, 2)} mm/day (${(last.value / mean * 100).toStringAsFixed(1)}% of mean, ${_status(last.value)})',
          'Wettest year: ${wet.key} (${_sg(wet.value, 2)} mm/day)',
          'Driest year: ${dry.key} (${_sg(dry.value, 2)} mm/day)',
          'Long-term mean: $globalMeanPrecipitation mm/day',
        ],
        subtitle: '${e.first.key} to ${last.key}',
      );
    });

TableTip oceanLandGlobalTip() => _guardTip('Ocean, land and global', () {
      if (oceanLandGlobalAnomaly.isEmpty) {
        return const TableTip('Ocean, land and global', ['No data']);
      }
      return TableTip('Ocean, land and global', [
        for (final e in oceanLandGlobalAnomaly.entries)
          '${e.key}: ${_sg(e.value, 2)} mm/day',
      ]);
    });

TableTip anomalyClassesTip() => _guardTip('Anomaly classes', () {
      if (anomalyClasses.isEmpty) {
        return const TableTip('Anomaly classes', ['No data']);
      }
      final top = anomalyClasses.reduce((a, b) => a.$3 >= b.$3 ? a : b);
      final wetShare = anomalyClasses
          .where((c) => c.$1.toLowerCase().contains('wet'))
          .fold<double>(0, (s, c) => s + c.$3);
      final dryShare = anomalyClasses
          .where((c) => c.$1.toLowerCase().contains('dry'))
          .fold<double>(0, (s, c) => s + c.$3);
      return TableTip('Anomaly classes', [
        'Largest class: ${top.$1} (${top.$3.toStringAsFixed(0)}, ${top.$2})',
        'Wet side: ${wetShare.toStringAsFixed(0)}, dry side: ${dryShare.toStringAsFixed(0)}',
      ]);
    });

TableTip precipitationCanvasTip() => _guardTip('Canvas chart data', () {
      final years = precipitationYearsTip();
      final ocean = oceanLandGlobalAnomaly['Ocean'] ?? 0.0;
      final land = oceanLandGlobalAnomaly['Land'] ?? 0.0;
      return TableTip('Canvas chart data', [
        years.lines.isNotEmpty ? years.lines.first : 'No yearly data',
        'Ocean ${_sg(ocean, 2)}, land ${_sg(land, 2)} mm/day',
        '${anomalyClasses.length} anomaly classes available as a series',
      ]);
    });

TableTip temperatureCanvasTip() => _guardTip('Temperature canvas data', () {
      final d = temperatureAnomalyByDecade.entries.toList();
      if (d.isEmpty) return const TableTip('Temperature canvas data', ['No data']);
      final last = d.last;
      final prev = d.length >= 2 ? d[d.length - 2] : last;
      final warm = warmestYears.entries.isEmpty
          ? null
          : warmestYears.entries.reduce((a, b) => a.value >= b.value ? a : b);
      return TableTip(
        'Latest decade: ${last.key}',
        [
          '${last.key}: ${_sg(last.value, 2)}\u00B0C (${_sg(last.value - prev.value, 2)}\u00B0C vs ${prev.key})',
          if (warm != null) 'Warmest year on record: ${warm.key} (${_sg(warm.value, 2)}\u00B0C)',
          'Base period 1951-1980; *2020s = 2020-2025 only',
        ],
      );
    });

TableTip vegetationContinentTip() => _guardTip('Greenness, 2020s', () {
      final e = vegetationIndexByContinent.entries.where((x) => x.value.isNotEmpty).toList();
      if (e.isEmpty) return const TableTip('Greenness, 2020s', ['No data']);
      final high = e.reduce((a, b) => a.value.last >= b.value.last ? a : b);
      final low = e.reduce((a, b) => a.value.last <= b.value.last ? a : b);
      return TableTip('Greenness, 2020s', [
        'Greenest: ${high.key} (${high.value.last.toStringAsFixed(2)})',
        'Least green: ${low.key} (${low.value.last.toStringAsFixed(2)})',
        'Continents tracked: ${e.length}',
      ]);
    });

TableTip vegetationRankingTip() => _guardTip('Trend, 2000s to 2020s', () {
      final r = vegetationTrendRanking();
      if (r.isEmpty) return const TableTip('Trend, 2000s to 2020s', ['No data']);
      return TableTip('Trend, 2000s to 2020s', [
        'Biggest gain: ${r.first.key} (${_sg(r.first.value, 2)})',
        'Weakest: ${r.last.key} (${_sg(r.last.value, 2)})',
      ]);
    });

TableTip vegetationCoverTip() => _guardTip('Index legend', () {
      if (vegetationCover.isEmpty) return const TableTip('Index legend', ['No data']);
      final top = vegetationCover.reduce((a, b) => a.$3 >= b.$3 ? a : b);
      return TableTip('Index legend', [
        '${vegetationCover.length} cover classes',
        'Widest band: ${top.$1} (${top.$2})',
        'Above 0.6 means ${vegetationCover.last.$2.toLowerCase()}',
      ]);
    });

TableTip vegetationCanvasTip() => _guardTip('Canvas chart data', () {
      final r = vegetationTrendRanking();
      if (r.isEmpty) return const TableTip('Canvas chart data', ['No data']);
      return TableTip('Canvas chart data', [
        '4 series: index for 2000s, 2010s, 2020s and the change',
        'Biggest change: ${r.first.key} (${_sg(r.first.value, 2)})',
      ]);
    });

TableTip droughtRegionsTip() => _guardTip('Soil moisture findings', () {
      if (soilMoistureFindings.isEmpty) {
        return const TableTip('Soil moisture findings', ['No data']);
      }
      return TableTip('Soil moisture findings', [
        for (final f in soilMoistureFindings) '${f.$1} (${f.$2}): ${f.$3}',
      ]);
    });

TableTip droughtRainfallTip() => _guardTip('Annual rainfall', () {
      final national = annualRainfallMm['South Africa (national)'];
      final cape = annualRainfallMm['Western Cape'];
      final nsw = annualRainfallMm['New South Wales'];
      return TableTip('Annual rainfall', [
        if (national != null && cape != null && national != 0)
          'Western Cape: ${cape.toStringAsFixed(0)} mm, ${(cape / national * 100).toStringAsFixed(0)}% of the national ${national.toStringAsFixed(0)} mm',
        if (nsw != null) 'New South Wales: ${nsw.toStringAsFixed(0)} mm',
      ]);
    });

TableTip droughtWheatTip() => _guardTip('Winter wheat', () {
      if (winterWheat2018.isEmpty) return const TableTip('Winter wheat', ['No data']);
      final last = winterWheat2018.last;
      return TableTip('Winter wheat, ${last.$1}', [
        'Crop ${last.$2 >= 0 ? '+' : ''}${last.$2}%, area ${last.$3 >= 0 ? '+' : ''}${last.$3}% vs last year',
        'Expected yield: ${last.$4}',
      ]);
    });

TableTip droughtCaliforniaTip() => _guardTip('California 2015', () {
      if (california2015.length < 3) {
        return const TableTip('California 2015', ['Incomplete data']);
      }
      return TableTip('California 2015', [
        'Exceptional drought: ${california2015[0].$3} in April, ${california2015[1].$3} in mid May',
        'Irrigation share: ${california2015[2].$3} of water used',
      ]);
    });

TableTip droughtCanvasTip() => _guardTip('Canvas chart data', () {
      return TableTip('Canvas chart data', [
        droughtRainfallTip().lines.first,
        droughtWheatTip().lines.first,
        droughtCaliforniaTip().lines.first,
      ]);
    });

TableTip datasetTip(TelemetryDataset d) => _guardTip(d.title, () {
      if (d.rows.isEmpty) return TableTip(d.title, ['No rows', 'Unit ${d.unit}']);
      final last = d.rows.last;
      final sourceName = d.sources.isNotEmpty ? d.sources.first.name : 'Unknown';
      return TableTip(
        '${d.title}: latest row',
        [
          [
            for (var i = 0; i < d.columns.length && i < last.length; i++)
              '${d.columns[i]} ${last[i]}',
          ].join(', '),
          '${d.rows.length} rows, unit ${d.unit}',
          'Source: $sourceName',
        ],
      );
    });
