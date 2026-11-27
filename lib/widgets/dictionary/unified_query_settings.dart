import 'package:modu_reader/widgets/settings/setting_help_title.dart';
import 'package:modu_reader/widgets/reading_page/reader_menu_appearance.dart';
import 'package:modu_reader/config/shared_preference_provider.dart';
import 'package:modu_reader/l10n/modu_strings.dart';
import 'package:modu_reader/models/unified_query.dart';
import 'package:modu_reader/page/settings_page/translate.dart';
import 'package:modu_reader/page/settings_page/selection_toolbar.dart';
import 'package:flutter/material.dart';

class UnifiedQuerySettings extends StatefulWidget {
  const UnifiedQuerySettings({super.key, this.section, this.draftScreen});
  final QuerySection? section;
  final String? draftScreen;
  @override
  State<UnifiedQuerySettings> createState() => _UnifiedQuerySettingsState();
}

class _UnifiedQuerySettingsState extends State<UnifiedQuerySettings> {
  late final prefs = UnifiedQueryPreferences.load(Prefs().prefs);
  late final knowledge = TextEditingController(text: prefs.knowledgePrompt);
  late final classical = TextEditingController(text: prefs.classicalPrompt);
  Future<void> writes = Future.value();
  String? error;
  String t(String zh, String en) => ModuStrings.text(context, zh, en);
  @override
  void dispose() {
    knowledge.dispose();
    classical.dispose();
    super.dispose();
  }

  Future<void> save() async {
    prefs.knowledgePrompt = knowledge.text.trim();
    prefs.classicalPrompt = classical.text.trim();
    writes = writes.then((_) async {
      await prefs.save(Prefs().prefs);
      if (mounted) setState(() => error = null);
    }).catchError((Object e) {
      if (mounted) {
        setState(() {
          error = t('保存失败，请重试', 'Save failed. Please retry.');
        });
      }
    });
    await writes;
  }

  Widget destination(String title, Widget body) => ListTile(
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
              builder: (_) =>
                  Scaffold(appBar: AppBar(title: Text(title)), body: body))));

  @override
  Widget build(BuildContext context) {
    final section = widget.section;
    return Scaffold(
      appBar: AppBar(
          title: Text(section == null
              ? t('综合查询设置', 'Lookup settings')
              : t(section.zh, section.en))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (section == null) ...[
          Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(t('拖动调整汇总顺序，调整后使用自定义排序。',
                  'Drag to reorder overview results; reordering switches to custom order.'))),
          ReorderableListView.builder(
              key: const ValueKey('query-section-order'),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              itemCount: prefs.order.length,
              onReorderItem: (oldIndex, newIndex) {
                setState(() {
                  prefs.order.insert(newIndex, prefs.order.removeAt(oldIndex));
                  prefs.smartOrder = false;
                });
                save();
              },
              itemBuilder: (context, index) {
                final s = prefs.order[index];
                return Row(key: ValueKey('query-order-${s.name}'), children: [
                  ReorderableDragStartListener(
                      key: ValueKey('query-drag-${s.name}'),
                      index: index,
                      child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Icon(Icons.drag_indicator,
                              semanticLabel: t('拖动排序', 'Drag to reorder')))),
                  Expanded(
                      child: CheckboxListTile(
                          key: ValueKey('query-include-${s.name}'),
                          title: Text(t(s.zh, s.en)),
                          value: prefs.included.contains(s),
                          onChanged: (v) {
                            setState(() {
                              v == true
                                  ? prefs.included.add(s)
                                  : prefs.included.remove(s);
                            });
                            save();
                          })),
                ]);
              }),
          SwitchListTile(
              key: const ValueKey('query-smart-order'),
              title: SettingHelp(
                  title: Text(t('按查询文本智能排序', 'Order by query text')),
                  description: Text(t("按相关程度排序；关闭后使用自定义顺序。",
                      "Sort by relevance, or turn off to use your own order."))),
              value: prefs.smartOrder,
              onChanged: (v) {
                setState(() => prefs.smartOrder = v);
                save();
              }),
          ListTile(
              title: Text(t('独立划词按钮开关', 'Standalone selection actions')),
              subtitle: Text(t('翻译等入口仍可单独开启。',
                  'Translation shortcuts remain available.')),
              onTap: () => showSelectionToolbarSettings(context,
                  readerAppearance: ReaderMenuAppearance.translucent(context))),
        ],
        if (section == null || section == QuerySection.translation)
          SwitchListTile(
              title: Text(t('结合选文上下文', 'Include selection context')),
              subtitle: Text(t('仅翻译使用。', 'For translation only.')),
              value: prefs.useContext,
              onChanged: (v) {
                setState(() => prefs.useContext = v);
                save();
              }),
        if (section == null || section == QuerySection.translation)
          destination(
              t('翻译服务设置', 'Translation settings'), const TranslateSetting()),
        if (error != null)
          Text(error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error)),
        const SizedBox(height: 16),
        if (error != null)
          TextButton(onPressed: save, child: Text(t('重试', 'Retry'))),
        const SizedBox(height: 32),
      ]),
    );
  }
}
