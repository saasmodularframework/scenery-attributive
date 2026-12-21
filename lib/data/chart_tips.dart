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
    return TableTip(
      title,
      [
        for (final r in rows.take(max))
          if (r.length < 2)
            r.join()
          else
            '${r[0]}: ${[
              for (var i = 1; i < r.length; i++) '${i < headers.length ? '${headers[i]} ' : ''}${r[i]}'.trim(),
            ].join(', ')}',
        if (rows.length > max) '+ ${rows.length - max} more rows in the table',
      ],
      subtitle: subtitle,
    );
  }
}

String _sg(double v, int d) => (v >= 0 ? '+' : '') + v.toStringAsFixed(d);
String _status(double v) => v > 0.015 ? 'wet' : (v < -0.015 ? 'dry' : 'normal');

TableTip precipitationYearsTip() {
  final e = precipitationAnomalyByYear.entries.toList();
  final last = e.last;
  final wet = e.reduce((a, b) => a.value >= b.value ? a : b);
  final dry = e.reduce((a, b) => a.value <= b.value ? a : b);
  return TableTip(
    'Latest: ${last.key}',
    [
      '${last.key}: ${_sg(last.value, 2)} mm/day (${(last.value / globalMeanPrecipitation * 100).toStringAsFixed(1)}% of mean, ${_status(last.value)})',
      'Wettest year: ${wet.key} (${_sg(wet.value, 2)} mm/day)',
      'Driest year: ${dry.key} (${_sg(dry.value, 2)} mm/day)',
      'Long-term mean: $globalMeanPrecipitation mm/day',
    ],
    subtitle: '${e.first.key} to ${last.key}',
  );
}

TableTip oceanLandGlobalTip() {
  return TableTip('Ocean, land and global', [
    for (final e in oceanLandGlobalAnomaly.entries) '${e.key}: ${_sg(e.value, 2)} mm/day',
  ]);
}

TableTip anomalyClassesTip() {
  final top = anomalyClasses.reduce((a, b) => a.$3 >= b.$3 ? a : b);
  final wetShare = anomalyClasses.where((c) => c.$1.toLowerCase().contains('wet')).fold<double>(0, (s, c) => s + c.$3);
  final dryShare = anomalyClasses.where((c) => c.$1.toLowerCase().contains('dry')).fold<double>(0, (s, c) => s + c.$3);
  return TableTip('Anomaly classes', [
    'Largest class: ${top.$1} (${top.$3.toStringAsFixed(0)}, ${top.$2})',
    'Wet side: ${wetShare.toStringAsFixed(0)}, dry side: ${dryShare.toStringAsFixed(0)}',
  ]);
}

TableTip precipitationCanvasTip() {
  final years = precipitationYearsTip();
  return TableTip('Canvas chart data', [
    years.lines.first,
    'Ocean ${_sg(oceanLandGlobalAnomaly['Ocean']!, 2)}, land ${_sg(oceanLandGlobalAnomaly['Land']!, 2)} mm/day',
    '${anomalyClasses.length} anomaly classes available as a series',
  ]);
}

TableTip temperatureCanvasTip() {
  final d = temperatureAnomalyByDecade.entries.toList();
  final last = d.last, prev = d[d.length - 2];
  final warm = warmestYears.entries.reduce((a, b) => a.value >= b.value ? a : b);
  return TableTip(
    'Latest decade: ${last.key}',
    [
      '${last.key}: ${_sg(last.value, 2)}\u00B0C (${_sg(last.value - prev.value, 2)}\u00B0C vs ${prev.key})',
      'Warmest year on record: ${warm.key} (${_sg(warm.value, 2)}\u00B0C)',
      'Base period 1951-1980; *2020s = 2020-2025 only',
    ],
  );
}

TableTip vegetationContinentTip() {
  final e = vegetationIndexByContinent.entries.toList();
  final high = e.reduce((a, b) => a.value.last >= b.value.last ? a : b);
  final low = e.reduce((a, b) => a.value.last <= b.value.last ? a : b);
  return TableTip('Greenness, 2020s', [
    'Greenest: ${high.key} (${high.value.last.toStringAsFixed(2)})',
    'Least green: ${low.key} (${low.value.last.toStringAsFixed(2)})',
    'Continents tracked: ${e.length}',
  ]);
}

TableTip vegetationRankingTip() {
  final r = vegetationTrendRanking();
  return TableTip('Trend, 2000s to 2020s', [
    'Biggest gain: ${r.first.key} (${_sg(r.first.value, 2)})',
    'Weakest: ${r.last.key} (${_sg(r.last.value, 2)})',
  ]);
}

TableTip vegetationCoverTip() {
  final top = vegetationCover.reduce((a, b) => a.$3 >= b.$3 ? a : b);
  return TableTip('Index legend', [
    '${vegetationCover.length} cover classes',
    'Widest band: ${top.$1} (${top.$2})',
    'Above 0.6 means ${vegetationCover.last.$2.toLowerCase()}',
  ]);
}

TableTip vegetationCanvasTip() {
  final r = vegetationTrendRanking();
  return TableTip('Canvas chart data', [
    '4 series: index for 2000s, 2010s, 2020s and the change',
    'Biggest change: ${r.first.key} (${_sg(r.first.value, 2)})',
  ]);
}

TableTip droughtRegionsTip() {
  return TableTip('Soil moisture findings', [
    for (final f in soilMoistureFindings) '${f.$1} (${f.$2}): ${f.$3}',
  ]);
}

TableTip droughtRainfallTip() {
  final national = annualRainfallMm['South Africa (national)']!;
  final cape = annualRainfallMm['Western Cape']!;
  return TableTip('Annual rainfall', [
    'Western Cape: ${cape.toStringAsFixed(0)} mm, ${(cape / national * 100).toStringAsFixed(0)}% of the national ${national.toStringAsFixed(0)} mm',
    'New South Wales: ${annualRainfallMm['New South Wales']!.toStringAsFixed(0)} mm',
  ]);
}

TableTip droughtWheatTip() {
  final last = winterWheat2018.last;
  return TableTip('Winter wheat, ${last.$1}', [
    'Crop ${last.$2 >= 0 ? '+' : ''}${last.$2}%, area ${last.$3 >= 0 ? '+' : ''}${last.$3}% vs last year',
    'Expected yield: ${last.$4}',
  ]);
}

TableTip droughtCaliforniaTip() {
  return TableTip('California 2015', [
    'Exceptional drought: ${california2015[0].$3} in April, ${california2015[1].$3} in mid May',
    'Irrigation share: ${california2015[2].$3} of water used',
  ]);
}

TableTip droughtCanvasTip() {
  return TableTip('Canvas chart data', [
    droughtRainfallTip().lines.first,
    droughtWheatTip().lines.first,
    droughtCaliforniaTip().lines.first,
  ]);
}

TableTip datasetTip(TelemetryDataset d) {
  final last = d.rows.last;
  return TableTip(
    '${d.title}: latest row',
    [
      [
        for (var i = 0; i < d.columns.length && i < last.length; i++) '${d.columns[i]} ${last[i]}',
      ].join(', '),
      '${d.rows.length} rows, unit ${d.unit}',
      'Source: ${d.sources.first.name}',
    ],
  );
}
