import 'package:modu_reader/widgets/reading_page/reader_menu_appearance.dart';
import 'package:modu_reader/config/shared_preference_provider.dart';
import 'package:modu_reader/l10n/modu_strings.dart';
import 'package:modu_reader/models/unified_query.dart';
import 'package:modu_reader/widgets/context_menu/translation_menu.dart';
import 'package:modu_reader/widgets/dictionary/unified_query_settings.dart';
import 'package:flutter/material.dart';

class UnifiedQuery extends StatefulWidget {
  const UnifiedQuery(
      {super.key,
      required this.text,
      this.contextText,
      this.panelBuilder,
      this.initialSection});
  final QuerySection? initialSection;
  final String text;
  final String? contextText;
  // Allows layout/lifecycle regression tests without contacting real services.
  final Widget Function(QuerySection, String)? panelBuilder;
  @override
  State<UnifiedQuery> createState() => _UnifiedQueryState();
}

class _UnifiedQueryState extends State<UnifiedQuery> {
  late final input = TextEditingController(text: widget.text.trim());
  late String query = widget.text.trim();
  late var prefs = UnifiedQueryPreferences.load(Prefs().prefs);
  late QuerySection? tab = widget.initialSection;
  final panels = <QuerySection, Widget>{};
  int revision = 0;
  String t(String zh, String en) => ModuStrings.text(context, zh, en);
  String label(QuerySection section) => t(section.zh, section.en);
  String? get sourceContext => prefs.useContext && query == widget.text.trim()
      ? widget.contextText
      : null;
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  void search() {
    final next = input.text.trim();
    if (next.isEmpty) return;
    setState(() {
      query = next;
      revision++;
      panels.clear();
    });
    FocusScope.of(context).unfocus();
  }

  Future<void> settings([QuerySection? section]) async {
    await Navigator.push(
        context,
        MaterialPageRoute<bool>(
            builder: (_) => UnifiedQuerySettings(section: section)));
    if (!mounted) return;
    setState(() {
      prefs = UnifiedQueryPreferences.load(Prefs().prefs);
      for (final s in QuerySection.comprehensive) {
        if (section == null || section == s) panels.remove(s);
      }
    });
  }

  Widget panel(QuerySection section) {
    if (widget.panelBuilder != null) {
      return widget.panelBuilder!(section, query);
    }
    return TranslationMenu(
        content: query, contextText: sourceContext, embedded: true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final body =
        theme.textTheme.bodyMedium!.copyWith(fontSize: 15, height: 1.65);
    return Theme(
        data: theme.copyWith(
            textTheme: theme.textTheme.copyWith(
                bodyMedium: body,
                bodyLarge: body,
                bodySmall:
                    body.copyWith(fontSize: 12, color: colors.onSurfaceVariant),
                titleSmall:
                    body.copyWith(fontSize: 14, fontWeight: FontWeight.w500),
                titleMedium:
                    body.copyWith(fontSize: 19, fontWeight: FontWeight.w500),
                labelLarge:
                    body.copyWith(fontSize: 13, fontWeight: FontWeight.w500)),
            iconTheme: theme.iconTheme.copyWith(size: 20),
            cardTheme: CardThemeData(
                elevation: 0,
                color: ReaderMenuAppearance.translucent(context)
                    ? Colors.transparent
                    : colors.surface,
                surfaceTintColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(17),
                    side: BorderSide(color: colors.outlineVariant))),
            textButtonTheme: TextButtonThemeData(
                style: TextButton.styleFrom(
                    textStyle: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w500)))),
        child: DefaultTextStyle(
            style: body, child: Builder(builder: _buildContent)));
  }

  Widget _buildContent(BuildContext context) {
    final visible = tab == null ? queryOrder(query, prefs) : [tab!];
    for (final s in visible) {
      panels.putIfAbsent(
          s, () => KeyedSubtree(key: UniqueKey(), child: panel(s)));
    }
    final order = [
      ...visible,
      ...QuerySection.values.where((s) => !visible.contains(s))
    ];
    return SafeArea(
        top: false,
        child: Column(children: [
          Row(children: [
            const SizedBox(width: 16),
            const Icon(Icons.manage_search),
            const SizedBox(width: 8),
            Expanded(
                child: Text(t('综合查询', 'Look up'),
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontSize: 22, fontWeight: FontWeight.w500))),
            IconButton(
                key: const ValueKey('query-settings'),
                tooltip: t('查询设置', 'Lookup settings'),
                onPressed: () => settings(),
                icon: const Icon(Icons.settings_outlined)),
            IconButton(
                tooltip: t('关闭', 'Close'),
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close)),
          ]),
          Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: TextField(
                    key: const ValueKey('unified-query-input'),
                    controller: input,
                    style: const TextStyle(fontSize: 18, height: 1.4),
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => search(),
                    decoration: InputDecoration(
                        isDense: true,
                        filled: true,
                        fillColor: Theme.of(context).colorScheme.surface,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(13)),
                        labelText: t('查询内容', 'Query'),
                        suffixIcon: IconButton(
                            onPressed: search,
                            icon: const Icon(Icons.search))))),
          if (sourceContext?.trim().isNotEmpty == true)
            Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
                child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(sourceContext!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall))),
          SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(children: [
                for (final s in [
                  null,
                  ...prefs.order,
                  ...QuerySection.values
                      .where((s) => !QuerySection.comprehensive.contains(s))
                ])
                  Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                          key: ValueKey('query-tab-${s?.name ?? 'all'}'),
                          showCheckmark: false,
                          side: BorderSide.none,
                          backgroundColor: Colors.transparent,
                          selectedColor: Theme.of(context).colorScheme.primary,
                          shape: const StadiumBorder(),
                          labelStyle: TextStyle(
                              fontSize: 14,
                              color: tab == s
                                  ? Theme.of(context).colorScheme.onPrimary
                                  : Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant),
                          label:
                              Text(s == null ? t('综合', 'Overview') : label(s)),
                          selected: tab == s,
                          onSelected: (_) => setState(() {
                                tab = s;
                                FocusScope.of(context).unfocus();
                              }))),
              ])),
          if (tab == null)
            Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                        prefs.smartOrder
                            ? t('本机智能排序 · 各来源独立显示',
                                'Local ordering · separate sources')
                            : t('按自定义顺序显示', 'Custom order'),
                        style: Theme.of(context).textTheme.bodySmall))),
          Expanded(child: LayoutBuilder(builder: (context, viewport) {
            if (visible.isEmpty) {
              return Center(
                  child: Text(t('尚未选择综合查询内容，请在设置中勾选。',
                      'Choose overview sources in settings.')));
            }
            return SingleChildScrollView(
                key: ValueKey('query-scroll-$revision'),
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: Column(children: [
                  for (final s in order)
                    if (panels.containsKey(s))
                      Offstage(
                          key: ValueKey('query-panel-${s.name}-$revision'),
                          offstage: !visible.contains(s),
                          child: TickerMode(
                              enabled: visible.contains(s),
                              child: SizedBox(
                                  height: QuerySection.comprehensive.contains(s)
                                      ? null
                                      : viewport.maxHeight,
                                  child: Card(
                                      margin: const EdgeInsets.only(bottom: 12),
                                      clipBehavior: Clip.hardEdge,
                                      child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            SizedBox(
                                                height: 48,
                                                child: Row(children: [
                                                  const SizedBox(width: 12),
                                                  Icon(Icons.translate,
                                                      size: 18,
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .onSurfaceVariant),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                      child: Text(label(s),
                                                          style:
                                                              Theme.of(context)
                                                                  .textTheme
                                                                  .titleSmall)),
                                                  if (tab == null)
                                                    IconButton(
                                                        tooltip:
                                                            t('展开', 'Expand'),
                                                        icon: const Icon(
                                                            Icons.open_in_full,
                                                            size: 18),
                                                        onPressed: () =>
                                                            setState(
                                                                () => tab = s)),
                                                  IconButton(
                                                      tooltip: t('${s.zh}设置',
                                                          '${s.en} settings'),
                                                      icon: const Icon(
                                                          Icons
                                                              .settings_outlined,
                                                          size: 18),
                                                      onPressed: () =>
                                                          settings(s)),
                                                ])),
                                            if (QuerySection.comprehensive
                                                .contains(s))
                                              panels[s]!
                                            else
                                              Expanded(child: panels[s]!),
                                          ]))))),
                ]));
          })),
        ]));
  }
}
