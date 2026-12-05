import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SavedTopicsPage extends StatefulWidget {
  final List<Map<String, dynamic>> items;
  final String language;

  const SavedTopicsPage({
    super.key,
    required this.items,
    required this.language,
  });

  @override
  State<SavedTopicsPage> createState() => _SavedTopicsPageState();
}

class _SavedTopicsPageState extends State<SavedTopicsPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  final Set<String> _savedTopics = {};
  final Set<String> _watchLaterTopics = {};
  final List<String> _historyTopics = [];

  bool _isLoading = true;
  bool _isUpdating = false;

  static const String _savedKey = 'discoveredTopics';
  static const String _watchLaterKey = 'watchLaterTopics';
  static const String _historyKey = 'discoveryHistory';

  String get _language {
    if (widget.language == 'ru') return 'ru';
    if (widget.language == 'en') return 'en';
    return 'uz';
  }

  String tr(String uz, String ru, String en) {
    switch (_language) {
      case 'ru':
        return ru;
      case 'en':
        return en;
      default:
        return uz;
    }
  }

  String _text(Map<String, dynamic> item, String field) {
    final values = item[field];

    if (values is! Map) return '';

    return (values[_language] ?? values['uz'] ?? '').toString();
  }

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_handleTabChange);

    _loadData();
  }

  void _handleTabChange() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabChange);
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      if (!mounted) return;

      setState(() {
        _savedTopics
          ..clear()
          ..addAll(prefs.getStringList(_savedKey) ?? []);

        _watchLaterTopics
          ..clear()
          ..addAll(prefs.getStringList(_watchLaterKey) ?? []);

        _historyTopics
          ..clear()
          ..addAll(prefs.getStringList(_historyKey) ?? []);

        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      _showMessage(
        tr(
          'Kutubxonani yuklashda xatolik yuz berdi.',
          'Не удалось загрузить библиотеку.',
          'Could not load the library.',
        ),
      );
    }
  }

  List<Map<String, dynamic>> _itemsFor(Set<String> keys) {
    return widget.items.where((item) {
      return keys.contains(item['saveKey']);
    }).toList();
  }

  List<Map<String, dynamic>> get _savedItems => _itemsFor(_savedTopics);

  List<Map<String, dynamic>> get _watchLaterItems =>
      _itemsFor(_watchLaterTopics);

  List<Map<String, dynamic>> get _historyItems {
    final itemByKey = {
      for (final item in widget.items) item['saveKey'] as String: item,
    };

    return _historyTopics
        .map((key) => itemByKey[key])
        .whereType<Map<String, dynamic>>()
        .toList();
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<bool> _saveList(String key, List<String> values) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final success = await prefs.setStringList(key, values);

      if (!success) {
        throw Exception('Could not save preferences');
      }

      return true;
    } catch (_) {
      if (mounted) {
        _showMessage(
          tr(
            'Ma’lumotni saqlashda xatolik yuz berdi.',
            'Не удалось сохранить данные.',
            'Could not save the data.',
          ),
        );
      }

      return false;
    }
  }

  Future<void> _removeSavedTopic(Map<String, dynamic> item) async {
    if (_isUpdating) return;

    final key = item['saveKey'] as String?;
    if (key == null || !_savedTopics.contains(key)) return;

    setState(() => _isUpdating = true);

    final updated = {..._savedTopics}..remove(key);
    final success = await _saveList(_savedKey, updated.toList());

    if (!mounted) return;

    setState(() {
      _isUpdating = false;

      if (success) {
        _savedTopics
          ..clear()
          ..addAll(updated);
      }
    });

    if (success) {
      _showMessage(
        tr(
          'Mavzu saqlanganlardan olib tashlandi.',
          'Тема удалена из сохранённых.',
          'Topic removed from saved items.',
        ),
      );
    }
  }

  Future<void> _removeWatchLaterTopic(Map<String, dynamic> item) async {
    if (_isUpdating) return;

    final key = item['saveKey'] as String?;
    if (key == null || !_watchLaterTopics.contains(key)) return;

    setState(() => _isUpdating = true);

    final updated = {..._watchLaterTopics}..remove(key);
    final success = await _saveList(_watchLaterKey, updated.toList());

    if (!mounted) return;

    setState(() {
      _isUpdating = false;

      if (success) {
        _watchLaterTopics
          ..clear()
          ..addAll(updated);
      }
    });

    if (success) {
      _showMessage(
        tr(
          'Mavzu keyinroq ko‘rish ro‘yxatidan olindi.',
          'Тема удалена из списка «Посмотреть позже».',
          'Topic removed from Watch Later.',
        ),
      );
    }
  }

  Future<void> _removeHistoryTopic(Map<String, dynamic> item) async {
    if (_isUpdating) return;

    final key = item['saveKey'] as String?;
    if (key == null || !_historyTopics.contains(key)) return;

    setState(() => _isUpdating = true);

    final updated = [..._historyTopics]..remove(key);
    final success = await _saveList(_historyKey, updated);

    if (!mounted) return;

    setState(() {
      _isUpdating = false;

      if (success) {
        _historyTopics
          ..clear()
          ..addAll(updated);
      }
    });

    if (success) {
      _showMessage(
        tr(
          'Mavzu tarixdan o‘chirildi.',
          'Тема удалена из истории.',
          'Topic removed from history.',
        ),
      );
    }
  }

  Future<void> _clearHistory() async {
    if (_isUpdating || _historyTopics.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            tr('Tarixni tozalash', 'Очистить историю', 'Clear history'),
          ),
          content: Text(
            tr(
              'Barcha ko‘rilgan mavzular tarixini o‘chirmoqchimisiz?',
              'Вы хотите удалить всю историю просмотренных тем?',
              'Do you want to clear all viewed topics from history?',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(tr('Bekor qilish', 'Отмена', 'Cancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(tr('Tozalash', 'Очистить', 'Clear')),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isUpdating = true);

    final success = await _saveList(_historyKey, []);

    if (!mounted) return;

    setState(() {
      _isUpdating = false;

      if (success) {
        _historyTopics.clear();
      }
    });

    if (success) {
      _showMessage(
        tr(
          'Ko‘rish tarixi tozalandi.',
          'История просмотров очищена.',
          'Viewing history cleared.',
        ),
      );
    }
  }

  void _showDetails(Map<String, dynamic> item) {
    final color = item['color'] as Color;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 26),
              Container(
                width: 66,
                height: 66,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(item['icon'] as IconData, color: color, size: 34),
              ),
              const SizedBox(height: 20),
              Text(
                _text(item, 'title'),
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                _text(item, 'subtitle'),
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 14),
              Text(
                _text(item, 'tag'),
                style: TextStyle(color: color, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(sheetContext),
                  child: Text(tr('Yopish', 'Закрыть', 'Close')),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String description,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 68, color: colors.onSurfaceVariant),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopicList({
    required List<Map<String, dynamic>> items,
    required String emptyTitle,
    required String emptyDescription,
    required IconData emptyIcon,
    required String action,
    required Future<void> Function(Map<String, dynamic>) onRemove,
  }) {
    if (items.isEmpty) {
      return _buildEmptyState(
        icon: emptyIcon,
        title: emptyTitle,
        description: emptyDescription,
      );
    }

    final colors = Theme.of(context).colorScheme;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final color = item['color'] as Color;

        return Card(
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 12),
          color: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: colors.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 10,
            ),
            leading: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(item['icon'] as IconData, color: color),
            ),
            title: Text(
              _text(item, 'title'),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text(
                _text(item, 'subtitle'),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            trailing: PopupMenuButton<String>(
              enabled: !_isUpdating,
              onSelected: (value) {
                if (value == 'remove') {
                  onRemove(item);
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'remove',
                  child: Row(
                    children: [
                      const Icon(
                        Icons.delete_outline_rounded,
                        color: Colors.red,
                      ),
                      const SizedBox(width: 8),
                      Text(action),
                    ],
                  ),
                ),
              ],
            ),
            onTap: () => _showDetails(item),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final savedItems = _savedItems;
    final watchLaterItems = _watchLaterItems;
    final historyItems = _historyItems;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          tr('Mening kutubxonam', 'Моя библиотека', 'My library'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: [
            Tab(
              icon: const Icon(Icons.bookmark_outline_rounded),
              text: tr('Saqlangan', 'Сохранённые', 'Saved'),
            ),
            Tab(
              icon: const Icon(Icons.watch_later_outlined),
              text: tr('Keyinroq', 'Позже', 'Watch later'),
            ),
            Tab(
              icon: const Icon(Icons.history_rounded),
              text: tr('Tarix', 'История', 'History'),
            ),
          ],
        ),
        actions: [
          if (!_isLoading && _tabController.index == 2)
            IconButton(
              tooltip: tr(
                'Tarixni tozalash',
                'Очистить историю',
                'Clear history',
              ),
              onPressed: _historyTopics.isEmpty || _isUpdating
                  ? null
                  : _clearHistory,
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                controller: _tabController,
                children: [
                  _buildTopicList(
                    items: savedItems,
                    emptyIcon: Icons.bookmark_border_rounded,
                    emptyTitle: tr(
                      'Saqlangan mavzular yo‘q',
                      'Нет сохранённых тем',
                      'No saved topics',
                    ),
                    emptyDescription: tr(
                      'Kashfiyot bo‘limida yoqqan mavzularingizni saqlang. Ular shu yerda ko‘rinadi.',
                      'Сохраняйте понравившиеся темы в разделе «Открытия». Они появятся здесь.',
                      'Save topics you like in Discover. They will appear here.',
                    ),
                    action: tr('O‘chirish', 'Удалить', 'Remove'),
                    onRemove: _removeSavedTopic,
                  ),
                  _buildTopicList(
                    items: watchLaterItems,
                    emptyIcon: Icons.watch_later_outlined,
                    emptyTitle: tr(
                      'Ro‘yxat hozircha bo‘sh',
                      'Список пока пуст',
                      'Your list is empty',
                    ),
                    emptyDescription: tr(
                      'Mavzu tafsilotlaridan “Keyinroq ko‘rish” tugmasini bosing.',
                      'Добавляйте темы кнопкой «Посмотреть позже» в описании темы.',
                      'Add topics using the Watch Later button in topic details.',
                    ),
                    action: tr('O‘chirish', 'Удалить', 'Remove'),
                    onRemove: _removeWatchLaterTopic,
                  ),
                  Column(
                    children: [
                      if (historyItems.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  tr(
                                    'So‘nggi ko‘rilgan mavzular',
                                    'Недавно просмотренные темы',
                                    'Recently viewed topics',
                                  ),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Text(
                                '${historyItems.length}',
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      Expanded(
                        child: _buildTopicList(
                          items: historyItems,
                          emptyIcon: Icons.history_rounded,
                          emptyTitle: tr(
                            'Ko‘rish tarixi bo‘sh',
                            'История просмотров пуста',
                            'Viewing history is empty',
                          ),
                          emptyDescription: tr(
                            'Kashfiyot bo‘limida ochgan mavzularingiz shu yerda ko‘rinadi.',
                            'Темы, которые вы открываете в разделе «Открытия», появятся здесь.',
                            'Topics you open in Discover will appear here.',
                          ),
                          action: tr(
                            'Tarixdan o‘chirish',
                            'Удалить из истории',
                            'Remove from history',
                          ),
                          onRemove: _removeHistoryTopic,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}
