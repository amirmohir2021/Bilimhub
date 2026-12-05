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

class _SavedTopicsPageState extends State<SavedTopicsPage> {
  final Set<String> _savedTopics = {};
  bool _isLoading = true;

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
    final rawValues = item[field];

    if (rawValues is! Map) return '';

    return (rawValues[_language] ?? rawValues['uz'] ?? '').toString();
  }

  @override
  void initState() {
    super.initState();
    _loadSavedTopics();
  }

  Future<void> _loadSavedTopics() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList('discoveredTopics') ?? [];

      if (!mounted) return;

      setState(() {
        _savedTopics
          ..clear()
          ..addAll(saved);
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      _showMessage(
        tr(
          'Saqlangan mavzularni yuklashda xatolik yuz berdi.',
          'Не удалось загрузить сохранённые темы.',
          'Could not load saved topics.',
        ),
      );
    }
  }

  List<Map<String, dynamic>> get _savedItems {
    return widget.items.where((item) {
      return _savedTopics.contains(item['saveKey']);
    }).toList();
  }

  Future<void> _removeTopic(Map<String, dynamic> item) async {
    final key = item['saveKey'] as String?;
    if (key == null || !_savedTopics.contains(key)) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final updatedTopics = {..._savedTopics}..remove(key);

      final success = await prefs.setStringList(
        'discoveredTopics',
        updatedTopics.toList(),
      );

      if (!success) {
        throw Exception('Could not save updated topics');
      }

      if (!mounted) return;

      setState(() {
        _savedTopics
          ..clear()
          ..addAll(updatedTopics);
      });

      _showMessage(
        tr(
          'Mavzu kutubxonadan o‘chirildi.',
          'Тема удалена из библиотеки.',
          'Topic removed from library.',
        ),
      );
    } catch (_) {
      if (!mounted) return;

      _showMessage(
        tr(
          'Mavzuni o‘chirishda xatolik yuz berdi.',
          'Не удалось удалить тему.',
          'Could not remove the topic.',
        ),
      );
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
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
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    _removeTopic(item);
                  },
                  icon: const Icon(Icons.bookmark_remove_outlined),
                  label: Text(
                    tr(
                      'Kutubxonadan o‘chirish',
                      'Удалить из библиотеки',
                      'Remove from library',
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(Color color) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bookmark_border_rounded, size: 68, color: color),
            const SizedBox(height: 18),
            Text(
              tr(
                'Kutubxonangiz hozircha bo‘sh',
                'Ваша библиотека пока пуста',
                'Your library is empty for now',
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              tr(
                'Kashfiyot bo‘limida yoqqan mavzularingizni saqlang. Ular shu yerda ko‘rinadi.',
                'Сохраняйте понравившиеся темы в разделе «Открытия». Они появятся здесь.',
                'Save topics you like in Discover. They will appear here.',
              ),
              textAlign: TextAlign.center,
              style: TextStyle(color: color, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final items = _savedItems;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          tr('Mening kutubxonam', 'Моя библиотека', 'My library'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : items.isEmpty
            ? _buildEmptyState(colors.onSurfaceVariant)
            : ListView.builder(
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
                        onSelected: (value) {
                          if (value == 'remove') {
                            _removeTopic(item);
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
                                Text(tr('O‘chirish', 'Удалить', 'Remove')),
                              ],
                            ),
                          ),
                        ],
                      ),
                      onTap: () => _showDetails(item),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
