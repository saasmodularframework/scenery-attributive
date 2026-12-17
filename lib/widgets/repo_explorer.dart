import 'package:directory_tree/directory_tree.dart' as dt;
import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../pages_registry.dart';

const _root = '/ecosystem_viewer';

/// Where each page lives in the repository. A file that holds several pages
/// (media.dart, services_agenda.dart, ...) is listed as `file.dart/ClassName`,
/// like the outline of a file in an IDE explorer.
const Map<String, String> pageSources = {
  'home': 'lib/screens/home_screen.dart',
  'main': 'lib/main.dart',
  'metrics': 'lib/pages/home.dart',
  'scenes': 'lib/pages/scenes.dart',
  'scenery': 'lib/pages/scenery.dart',
  'pictures': 'lib/pages/media.dart/PicturesPage',
  'videos': 'lib/pages/media.dart/VideosPage',
  'videos-vimeo': 'lib/pages/media.dart/VimeoPage',
  'earth-science': 'lib/pages/earth_science.dart',
  'precipitation': 'lib/pages/precipitation.dart',
  'temperature': 'lib/pages/temperature.dart',
  'vegetation': 'lib/pages/vegetation.dart',
  'drought': 'lib/pages/drought.dart',
  'about': 'lib/pages/about_company.dart/AboutPage',
  'contact': 'lib/pages/about_company.dart/ContactPage',
  'app-dev-services': 'lib/pages/services_agenda.dart/ServicesPage',
  'coding-agenda': 'lib/pages/services_agenda.dart/AgendaPage',
  'notes': 'lib/pages/notes.dart',
  'survey': 'lib/pages/survey.dart/SurveyPage',
  'questionnaire': 'lib/pages/survey.dart/QuestionnairePage',
  'chart': 'lib/pages/charts.dart',
  'pdf-library': 'lib/pages/pdf_library.dart/PdfLibraryPage',
  'admin': 'lib/pages/pdf_library.dart/AdminLoginPage',
};

final Map<String, String> _slugByPath = {
  for (final e in pageSources.entries) '$_root/${e.value}': e.key,
};

final dt.DirectoryTree _tree = dt.DirectoryTree.fromPaths(
  _slugByPath.keys.toList(),
  options: dt.TreeOptions(
    roots: dt.TreeRoots.fixed([_root]),
    order: dt.TreeOrder.alphabetical,
  ),
);

/// Expansion kept between pages, so the explorer looks the same on every page.
dt.ExpansionState? _savedExpansion;

/// The application's repository structure, drawn with `directory_tree`.
/// Tapping a page file opens that page; tapping a folder expands or collapses it.
class RepoExplorer extends StatefulWidget {
  final String currentSlug;

  /// True inside a Drawer: the drawer is closed before navigating.
  final bool closeOnSelect;

  const RepoExplorer({super.key, required this.currentSlug, this.closeOnSelect = false});

  @override
  State<RepoExplorer> createState() => _RepoExplorerState();
}

class _RepoExplorerState extends State<RepoExplorer> {
  String _query = '';
  late dt.TreeRows _rows = _flatten();

  dt.TreeRows _flatten() {
    final q = _query.trim();
    final filter = q.isEmpty ? null : dt.TreeQuery.parse(q);
    final saved = _savedExpansion;
    return saved == null
        ? _tree.flatten(filter: filter)
        : _tree.flatten(expansion: saved, filter: filter);
  }

  void _toggle(dt.TreeRow row) {
    setState(() {
      _rows = _rows.toggleNode(row.id);
      _savedExpansion = _rows.requestedExpansion;
    });
  }

  void _open(String slug) {
    if (widget.closeOnSelect) Navigator.pop(context);
    if (slug != widget.currentSlug) openPage(context, slug);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surfaceContainerLow,
      child: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Row(children: [
              const Icon(Icons.account_tree_outlined, size: 18),
              const SizedBox(width: 8),
              Text(context.tr('explorer'), style: Theme.of(context).textTheme.titleMedium),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: TextField(
              decoration: InputDecoration(
                isDense: true,
                prefixIcon: const Icon(Icons.search, size: 18),
                hintText: context.tr('searchFiles'),
                border: const OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() {
                _query = v;
                _rows = _flatten();
              }),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _rows.length,
              itemBuilder: (context, i) {
                final row = _rows[i];
                final slug = _slugByPath[row.id.value];
                final isFolder = row.hasChildren;
                final selected = slug != null && slug == widget.currentSlug;
                return InkWell(
                  key: ValueKey(row.id),
                  onTap: isFolder ? () => _toggle(row) : (slug == null ? null : () => _open(slug)),
                  child: Container(
                    color: selected ? cs.secondaryContainer : null,
                    padding: EdgeInsetsDirectional.only(start: 8.0 + row.depth * 14, end: 8, top: 6, bottom: 6),
                    child: Row(children: [
                      Icon(
                        isFolder
                            ? (row.isExpanded ? Icons.folder_open : Icons.folder)
                            : Icons.description_outlined,
                        size: 18,
                        color: isFolder ? cs.primary : cs.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          row.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontFamily: 'monospace',
                            fontWeight: (selected || row.isMatch) ? FontWeight.w700 : FontWeight.normal,
                          ),
                        ),
                      ),
                    ]),
                  ),
                );
              },
            ),
          ),
        ]),
      ),
    );
  }
}
