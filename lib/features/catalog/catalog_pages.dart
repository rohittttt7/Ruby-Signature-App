import 'package:material_ui/material_ui.dart';

import 'catalog.dart';

class CatalogPhoto extends StatelessWidget {
  const CatalogPhoto(this.image, {super.key, this.fit = BoxFit.cover});

  final String? image;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final fallback = ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Center(child: Icon(Icons.chair_outlined, size: 38)),
    );
    if (image == null) return fallback;
    return Image.asset(
      '$catalogAssetDirectory$image',
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}

class CatalogCard extends StatelessWidget {
  const CatalogCard({required this.entry, required this.open, super.key});
  final CatalogEntry entry;
  final VoidCallback open;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: open,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1.35,
            child: CatalogPhoto(entry.images.firstOrNull),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    entry.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.arrow_forward, size: 16),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class NativeHome extends StatelessWidget {
  const NativeHome({
    required this.catalog,
    required this.browse,
    required this.open,
    required this.appointment,
    required this.about,
    required this.contact,
    super.key,
  });

  final Catalog catalog;
  final ValueChanged<CatalogType> browse;
  final ValueChanged<CatalogEntry> open;
  final VoidCallback appointment;
  final VoidCallback about;
  final VoidCallback contact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Material(
          color: theme.colorScheme.primary,
          borderRadius: BorderRadius.circular(24),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 340),
                child: AspectRatio(
                  aspectRatio: 1.55,
                  child: CatalogPhoto(catalog.hero),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Interior design & home furnishings',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontFamily: 'serif',
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Made-to-measure curtains, soft furnishings and interiors.',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    FilledButton.tonalIcon(
                      onPressed: () => browse(CatalogType.product),
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('Browse products'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          margin: EdgeInsets.zero,
          child: ListTile(
            leading: const Icon(Icons.event_outlined),
            title: const Text('Request an appointment'),
            subtitle: const Text('Plan a consultation or showroom visit'),
            trailing: const Icon(Icons.chevron_right),
            onTap: appointment,
          ),
        ),
        const SizedBox(height: 22),
        Text('Featured collections', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final entry
                in catalog.entries
                    .where((entry) => entry.type == CatalogType.product)
                    .take(4))
              ActionChip(
                label: Text(entry.title),
                onPressed: () => open(entry),
              ),
          ],
        ),
        const SizedBox(height: 22),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Latest projects',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontFamily: 'serif',
              ),
            ),
            TextButton(
              onPressed: () => browse(CatalogType.project),
              child: const Text('Browse design inspirations'),
            ),
          ],
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth < 330 ? 1 : 2;
            final width = (constraints.maxWidth - (columns - 1) * 12) / columns;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final entry
                    in catalog.entries
                        .where((entry) => entry.type == CatalogType.project)
                        .take(4))
                  SizedBox(
                    width: width,
                    child: CatalogCard(entry: entry, open: () => open(entry)),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 26),
        Text('About Ruby’s Signature', style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        const Text(
          'Founded in 1999 by Ruby Gupta, Ruby’s Signature creates interiors and soft furnishings in Chandigarh and Yamunanagar.',
        ),
        if (catalog.portrait != null) ...[
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: AspectRatio(
              aspectRatio: 1.25,
              child: CatalogPhoto(catalog.portrait),
            ),
          ),
        ],
        TextButton(
          onPressed: about,
          child: const Text('Meet Ruby’s Signature'),
        ),
        TextButton(
          onPressed: contact,
          child: const Text('Showrooms & contact'),
        ),
      ],
    );
  }
}

class NativeExplore extends StatefulWidget {
  const NativeExplore({
    required this.catalog,
    required this.type,
    required this.open,
    super.key,
  });

  final Catalog catalog;
  final CatalogType type;
  final ValueChanged<CatalogEntry> open;

  @override
  State<NativeExplore> createState() => _NativeExploreState();
}

class _NativeExploreState extends State<NativeExplore> {
  final _search = TextEditingController();
  String _query = '';
  String? _room;
  String? _style;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesigns = widget.type == CatalogType.project;
    final catalog = widget.catalog.entries.where(
      (entry) => entry.type == widget.type,
    );
    final rooms = catalog.expand((entry) => entry.rooms).toSet();
    final styles = catalog.expand((entry) => entry.styles).toSet();
    final entries = catalog.where((entry) {
      return ('${entry.title} ${entry.location ?? ''}').toLowerCase().contains(
            _query,
          ) &&
          (_room == null || entry.rooms.contains(_room)) &&
          (_style == null || entry.styles.contains(_style));
    }).toList();
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth - 32;
        final columns = width < 330
            ? 1
            : width < 680
            ? 2
            : 3;
        final cardWidth = (width - (columns - 1) * 12) / columns;
        final rowCount = (entries.length / columns).ceil();

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          itemCount: entries.isEmpty ? 2 : rowCount + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _search,
                      textInputAction: TextInputAction.search,
                      onChanged: (value) =>
                          setState(() => _query = value.trim().toLowerCase()),
                      decoration: InputDecoration(
                        labelText: isDesigns
                            ? 'Search projects by name or location'
                            : 'Search the catalog',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _search.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Clear search',
                                onPressed: () {
                                  _search.clear();
                                  setState(() => _query = '');
                                },
                                icon: const Icon(Icons.close),
                              ),
                      ),
                    ),
                    if (isDesigns) ...[
                      const SizedBox(height: 12),
                      const Text('Room'),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final room in rooms)
                            FilterChip(
                              label: Text(room),
                              selected: _room == room,
                              onSelected: (selected) => setState(
                                () => _room = selected ? room : null,
                              ),
                            ),
                        ],
                      ),
                      const Text('Style'),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final style in styles)
                            FilterChip(
                              label: Text(style),
                              selected: _style == style,
                              onSelected: (selected) => setState(
                                () => _style = selected ? style : null,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              );
            }

            if (entries.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No matches. Try a different search or clear a filter.',
                  textAlign: TextAlign.center,
                ),
              );
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Wrap(
                spacing: 12,
                children: [
                  for (final entry
                      in entries.skip((index - 1) * columns).take(columns))
                    SizedBox(
                      width: cardWidth,
                      child: CatalogCard(
                        entry: entry,
                        open: () => widget.open(entry),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class CatalogDetail extends StatelessWidget {
  const CatalogDetail({
    required this.entry,
    required this.save,
    required this.appointment,
    this.enquire,
    super.key,
  });
  final CatalogEntry entry;
  final VoidCallback save;
  final VoidCallback appointment;
  final VoidCallback? enquire;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        entry.type == CatalogType.product ? 'Product collection' : 'Project',
      ),
      actions: [
        IconButton(
          onPressed: save,
          tooltip: 'Save design',
          icon: const Icon(Icons.bookmark_add_outlined),
        ),
      ],
    ),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          if (entry.images.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: AspectRatio(
                aspectRatio: 1.24,
                child: CatalogPhoto(entry.images.first),
              ),
            ),
          const SizedBox(height: 16),
          Text(
            entry.title,
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontFamily: 'serif'),
          ),
          if (entry.location case final location?) ...[
            const SizedBox(height: 8),
            Text(location, style: Theme.of(context).textTheme.titleSmall),
          ],
          if (entry.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(entry.description),
          ],
          if (entry.enquiryTip case final tip?) ...[
            const SizedBox(height: 16),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'What to share when you enquire',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(tip),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: enquire,
              icon: const Icon(Icons.mail_outline),
              label: const Text('Enquire about this collection'),
            ),
          ],
          if (entry.images.length > 1) ...[
            const SizedBox(height: 24),
            Text('Gallery', style: Theme.of(context).textTheme.titleLarge),
          ],
          for (final image in entry.images.skip(1))
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: AspectRatio(
                  aspectRatio: 1.24,
                  child: CatalogPhoto(image),
                ),
              ),
            ),
        ],
      ),
    ),
    bottomNavigationBar: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: FilledButton.icon(
          onPressed: appointment,
          icon: const Icon(Icons.event_outlined),
          label: Text(
            entry.type == CatalogType.project
                ? 'Request a similar design'
                : 'Request an appointment',
          ),
        ),
      ),
    ),
  );
}
