import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models/duaa_model.dart';
import '../ornament.dart';
import '../theme.dart';
import '../widgets.dart';
import 'about_screen.dart';

/// الرئيسية: بحث فوري، الأقسام الثلاثة، دعاء اليوم، ثم الأدعية.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.state});

  final AppState state;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();
  DuaaCategory? _category;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _select(DuaaCategory? category) =>
      setState(() => _category = category == _category ? null : category);

  Future<void> _showFilter() async {
    final picked = await showModalBottomSheet<(DuaaCategory?,)>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final category in [null, ...DuaaCategory.values])
              ListTile(
                minTileHeight: 56,
                leading: Icon(category?.icon ?? Icons.all_inclusive),
                title: Text(category?.label ?? 'كل الأدعية'),
                trailing: category == _category ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(context, (category,)),
              ),
          ],
        )),
      ),
    );
    if (picked != null && mounted) setState(() => _category = picked.$1);
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final searching = _search.text.trim().isNotEmpty;
    final results = state.duas
        .where((d) => (_category == null || d.category == _category) && d.matches(_search.text))
        .toList();

    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          sliver: SliverList.list(children: [
            Row(
              children: [
                const StarBadge(size: 34),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'أثر الدعاء',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
                IconButton(
                  iconSize: 28,
                  tooltip: 'عن التطبيق والخصوصية',
                  onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => const AboutScreen())),
                  icon: const Icon(Icons.info_outline),
                ),
                IconButton(
                  iconSize: 28,
                  tooltip: dark ? 'الوضع النهاري' : 'الوضع الليلي',
                  onPressed: () => state.setThemeMode(dark ? ThemeMode.light : ThemeMode.dark),
                  icon: Icon(dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
                ),
              ],
            ),
            const OrnamentDivider(),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'ابحث عن دعاء...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: searching
                          ? IconButton(
                              tooltip: 'مسح',
                              icon: const Icon(Icons.close),
                              onPressed: () => setState(_search.clear),
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.outlined(
                  iconSize: 28,
                  tooltip: 'تصفية',
                  onPressed: _showFilter,
                  icon: const Icon(Icons.tune),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, box) => Wrap(
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (final category in DuaaCategory.values)
                    SizedBox(
                      width: box.maxWidth / 3,
                      child: _CategoryTile(
                        category: category,
                        selected: category == _category,
                        onTap: () => _select(category),
                      ),
                    ),
                ],
              ),
            ),
            if (!searching && _category == null) ...[
              const SizedBox(height: 16),
              _DailyCard(state: state),
            ],
            const SizedBox(height: 8),
            const OrnamentDivider(),
          ]),
        ),
        if (results.isEmpty)
          const SliverToBoxAdapter(
            child: EmptyState(icon: Icons.search_off, message: 'لا توجد نتائج'),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            sliver: SliverList.builder(
              itemCount: results.length,
              itemBuilder: (_, i) => DuaaTile(state: state, duaa: results[i]),
            ),
          ),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.selected, required this.onTap});

  final DuaaCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        color: selected ? scheme.primary : null,
        shape: const ArchBorder(),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 30, 4, 16),
            child: Column(
              children: [
                Icon(category.icon, size: 40, color: selected ? scheme.onPrimary : AppColors.gold),
                const SizedBox(height: 10),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    category.label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: selected ? scheme.onPrimary : scheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DailyCard extends StatelessWidget {
  const _DailyCard({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final duaa = state.duaaOfTheDay;
    final favorite = state.isFavorite(duaa.id);
    final round = IconButton.styleFrom(
      backgroundColor: Colors.white12,
      foregroundColor: Colors.white,
      minimumSize: const Size(52, 52),
    );
    return Material(
      color: AppColors.teal,
      clipBehavior: Clip.antiAlias,
      shape: const IslamicBorder(side: BorderSide(color: AppColors.gold, width: 1.5), corner: 24),
      child: InkWell(
        onTap: () => openDuaa(context, state, duaa),
        child: CustomPaint(
          painter: const OrnamentPainter(AppColors.gold),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                const Text('دعاء اليوم',
                    style: TextStyle(color: AppColors.gold, fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Text(
                  duaa.text,
                  textAlign: TextAlign.center,
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontFamily: duaa.fontFamily,
                      fontSize: duaa.category == DuaaCategory.quran ? 25 : 20,
                      height: 2,
                      color: Colors.white),
                ),
                const SizedBox(height: 6),
                Text(duaa.source, style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white12,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () => openShare(context, duaa),
                        icon: const Icon(Icons.image_outlined),
                        label: const Text('مشاركة كصورة'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    IconButton(
                      style: round,
                      tooltip: 'المفضلة',
                      onPressed: () => state.toggleFavorite(duaa.id),
                      icon: Icon(favorite ? Icons.favorite : Icons.favorite_border),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// تبويب الأقسام.
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionHeading('الأقسام'),
        const SizedBox(height: 12),
        for (final category in DuaaCategory.values)
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              minTileHeight: 96,
              leading: StarBadge(size: 60, child: Icon(category.icon, size: 26, color: AppColors.gold)),
              title: Text(category.label,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              subtitle: Text(
                  'عدد الأدعية: ${state.duas.where((d) => d.category == category).length}'),
              trailing: const Icon(Icons.arrow_forward_ios_rounded),
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => Scaffold(
                  appBar: AppBar(title: Text(category.label)),
                  body: PatternBackground(
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        for (final duaa in state.duas.where((d) => d.category == category))
                          DuaaTile(state: state, duaa: duaa),
                      ],
                    ),
                  ),
                ),
              )),
            ),
          ),
      ],
    );
  }
}

/// تبويب المفضلة.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final favorites = state.favorites;
    if (favorites.isEmpty) {
      return const EmptyState(
        icon: Icons.favorite_border,
        message: 'لا توجد أدعية في المفضلة بعد\nاضغط على القلب في أي دعاء',
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionHeading('المفضلة'),
        const SizedBox(height: 12),
        for (final duaa in favorites) DuaaTile(state: state, duaa: duaa),
      ],
    );
  }
}

/// تبويب البحث.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, required this.state});

  final AppState state;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final results = widget.state.duas.where((d) => d.matches(_query)).toList();
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: SectionHeading('البحث'),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            onChanged: (value) => setState(() => _query = value),
            textInputAction: TextInputAction.search,
            decoration: const InputDecoration(
              hintText: 'اكتب كلمة من الدعاء أو عنوانه أو مصدره',
              prefixIcon: Icon(Icons.search),
            ),
          ),
        ),
        Expanded(
          child: results.isEmpty
              ? const EmptyState(icon: Icons.search_off, message: 'لا توجد نتائج')
              : ListView.builder(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: results.length,
                  itemBuilder: (_, i) => DuaaTile(state: widget.state, duaa: results[i]),
                ),
        ),
      ],
    );
  }
}
