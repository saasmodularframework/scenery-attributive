import 'package:dense_table/dense_table.dart';
import 'package:flutter/material.dart';

import '../data/telemetry_datasets.dart';
import '../data/chart_tips.dart';
import '../widgets/page_shell.dart';
import '../widgets/structured_table.dart' show TableTipButton;

class AllocatedSciencePage extends StatelessWidget {
  const AllocatedSciencePage({super.key});

  static const _headers = ['#', 'Dataset', 'Record', 'Measure', 'Value', 'Unit'];

  static List<List<Object>> _records() {
    final out = <List<Object>>[];
    for (final d in telemetryDatasets) {
      for (final r in d.rows) {
        for (var c = 1; c < d.columns.length; c++) {
          out.add([out.length + 1, d.title, '${r[0]}', d.columns[c], '${r[c]}', d.unit]);
        }
      }
    }
    return out;
  }

  static TableTip _tip(int records) => TableTip(
        '$records records',
        [
          for (final d in telemetryDatasets)
            '${d.title}: ${d.rows.last[0]}, ${d.columns[1]} ${d.rows.last[1]} ${d.unit}',
        ],
        subtitle: 'Latest record of each dataset',
      );

  @override
  Widget build(BuildContext context) {
    final data = _records();
    return PageShell(
      slug: 'allocated-science',
      title: 'Allocated Science',
      crumbs: const ['Earth Science', 'Allocated Science'],
      crumbSlugs: const ['earth-science', null],
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Flexible(
              child: Text(
                '${data.length} records from ${telemetryDatasets.length} Earth Science datasets '
                '(${telemetryDatasets.map((d) => d.title).join(', ')})',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            TableTipButton(color: Theme.of(context).colorScheme.primary, tip: _tip(data.length)),
          ]),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 96),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                boxShadow: Theme.of(context).brightness == Brightness.dark
                    ? null
                    : const [
                        BoxShadow(color: Color(0x33000000), blurRadius: 18, offset: Offset(0, 8)),
                        BoxShadow(color: Color(0x1F000000), blurRadius: 4, offset: Offset(0, 2)),
                      ],
              ),
              child: DenseTable(
                selectionMode: DenseSelectionMode.multi,
                showCheckboxColumn: true,
                headers: _headers,
                rowIdBuilder: (rowIndex) => rowIndex + 1,
                columnWidths: const {0: 56.0, 1: 150.0, 2: 150.0, 3: 200.0, 4: 110.0, 5: 120.0},
                data: data,
                style: Theme.of(context).brightness == Brightness.dark
                    ? const DenseStyle.light(rowHeight: 28.0, minColumnWidth: 40.0)
                    : const DenseStyle.light(rowHeight: 28.0, minColumnWidth: 40.0)
                        .copyWith(backgroundColor: const Color(0xFFDCDCD6)),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
