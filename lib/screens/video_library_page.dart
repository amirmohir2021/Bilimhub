import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class VideoLibraryPage extends StatefulWidget {
  const VideoLibraryPage({super.key});

  @override
  State<VideoLibraryPage> createState() => _VideoLibraryPageState();
}

class _VideoLibraryPageState extends State<VideoLibraryPage> {
  static const Color primaryColor = Color(0xFF3468F5);

  static const String savedKey = 'bilimhub_saved_videos';
  static const String historyKey = 'bilimhub_video_history';

  final TextEditingController _searchController = TextEditingController();

  List<String> _savedVideos = [];
  List<String> _watchedVideos = [];

  String _selectedAge = 'Barchasi';
  String _selectedCategory = 'Barchasi';
  String _selectedTab = 'Barchasi';

  bool _isLoading = true;

  final List<String> _ages = [
    'Barchasi',
    '6–8 yosh',
    '9–12 yosh',
    '13–16 yosh',
  ];

  final List<String> _categories = [
    'Barchasi',
    'IT',
    'Matematika',
    'Tabiat',
    'Fan',
    'Til',
    'San’at',
    'Muhandislik',
  ];

  final List<Map<String, dynamic>> _videos = [
    {
      'id': 'python_01',
      'title': 'Python dasturlashga kirish',
      'description': 'Dasturlash nima ekanini va Python yordamida ilk dasturingizni qanday yaratishni o‘rganing.',
      'category': 'IT',
      'age': '13–16 yosh',
      'duration': '12 daqiqa',
      'level': 'Boshlang‘ich',
      'icon': Icons.code_rounded,
      'color': Color(0xFF3468F5),
    },
    {
      'id': 'robotics_01',
      'title': 'Robototexnika olamiga sayohat',
      'description': 'Robotlar qanday ishlashi va ularning kundalik hayotdagi vazifalari bilan tanishing.',
      'category': 'Muhandislik',
      'age': '9–12 yosh',
      'duration': '10 daqiqa',
      'level': 'Boshlang‘ich',
      'icon': Icons.smart_toy_rounded,
      'color': Color(0xFF0D9488),
    },
    {
      'id': 'math_01',
      'title': 'Matematikaning qiziqarli sirlari',
      'description': 'Sonlar, mantiqiy savollar va kundalik hayotdagi matematik qoidalarni o‘rganing.',
      'category': 'Matematika',
      'age': '9–12 yosh',
      'duration': '9 daqiqa',
      'level': 'Boshlang‘ich',
      'icon': Icons.calculate_rounded,
      'color': Color(0xFF7C3AED),
    },
    {
      'id': 'space_01',
      'title': 'Koinot va sayyoralar',
      'description': 'Quyosh tizimi, sayyoralar va yulduzlar haqida qiziqarli ma’lumotlar.',
      'category': 'Fan',
      'age': '6–8 yosh',
      'duration': '8 daqiqa',
      'level': 'Boshlang‘ich',
      'icon': Icons.rocket_launch_rounded,
      'color': Color(0xFF2563EB),
    },
    {
      'id': 'nature_01',
      'title': 'Tabiatni asraylik',
      'description': 'Atrof-muhitni muhofaza qilish va tabiatga g‘amxo‘rlik qilishni o‘rganing.',
      'category': 'Tabiat',
      'age': '6–8 yosh',
      'duration': '7 daqiqa',
      'level': 'Boshlang‘ich',
      'icon': Icons.eco_rounded,
      'color': Color(0xFF16A34A),
    },
    {
      'id': 'english_01',
      'title': 'Ingliz tilidagi ilk so‘zlar',
      'description': 'Kundalik hayotda ishlatiladigan inglizcha so‘z va iboralarni o‘rganing.',
      'category': 'Til',
      'age': '6–8 yosh',
      'duration': '11 daqiqa',
      'level': 'Boshlang‘ich',
      'icon': Icons.language_rounded,
      'color': Color(0xFFEA580C),
    },
    {
      'id': 'design_01',
      'title': 'Dizayn va ijodkorlik',
      'description': 'Ranglar, shakllar va oddiy dizayn qoidalari orqali ijodiy fikrlashni rivojlantiring.',
      'category': 'San’at',
      'age': '9–12 yosh',
      'duration': '14 daqiqa',
      'level': 'Boshlang‘ich',
      'icon': Icons.palette_rounded,
      'color': Color(0xFFDB2777),
    },
    {
      'id': 'science_01',
      'title': 'Oddiy ilmiy tajribalar',
      'description': 'Tabiat hodisalarini tushunishga yordam beradigan xavfsiz tajribalar bilan tanishing.',
      'category': 'Fan',
      'age': '9–12 yosh',
      'duration': '13 daqiqa',
      'level': 'O‘rta',
      'icon': Icons.science_rounded,
      'color': Color(0xFF0891B2),
    },
    {
      'id': 'flutter_01',
      'title': 'Mobil ilovalar qanday yaratiladi?',
      'description': 'Flutter va dasturlash yordamida mobil ilovalar yaratish jarayoni bilan tanishing.',
      'category': 'IT',
      'age': '13–16 yosh',
      'duration': '16 daqiqa',
      'level': 'O‘rta',
      'icon': Icons.phone_android_rounded,
      'color': Color(0xFF4F46E5),
    },
    {
      'id': 'geometry_01',
      'title': 'Geometrik shakllar',
      'description': 'Uchburchak, kvadrat, doira va boshqa shakllarni kundalik hayotdan misollar orqali o‘rganing.',
      'category': 'Matematika',
      'age': '6–8 yosh',
      'duration': '6 daqiqa',
      'level': 'Boshlang‘ich',
      'icon': Icons.category_rounded,
      'color': Color(0xFF9333EA),
    },
    {
      'id': 'engineering_01',
      'title': 'Muhandislik va ixtirolar',
      'description': 'Insonlar yaratgan foydali ixtirolar va muhandislik yechimlari haqida bilib oling.',
      'category': 'Muhandislik',
      'age': '13–16 yosh',
      'duration': '15 daqiqa',
      'level': 'O‘rta',
      'icon': Icons.precision_manufacturing_rounded,
      'color': Color(0xFF0F766E),
    },
    {
      'id': 'art_01',
      'title': 'Rasm chizishni o‘rganamiz',
      'description': 'Oddiy shakllardan foydalanib rasm chizish va tasavvurni rivojlantirish.',
      'category': 'San’at',
      'age': '6–8 yosh',
      'duration': '9 daqiqa',
      'level': 'Boshlang‘ich',
      'icon': Icons.brush_rounded,
      'color': Color(0xFFE11D48),
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      _savedVideos = prefs.getStringList(savedKey) ?? [];
      _watchedVideos = prefs.getStringList(historyKey) ?? [];
      _isLoading = false;
    });
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList(savedKey, _savedVideos);
    await prefs.setStringList(historyKey, _watchedVideos);
  }

  Future<void> _toggleSaved(String id) async {
    setState(() {
      if (_savedVideos.contains(id)) {
        _savedVideos.remove(id);
      } else {
        _savedVideos.add(id);
      }
    });

    await _saveData();
  }

  Future<void> _markAsWatched(String id) async {
    setState(() {
      _watchedVideos.remove(id);
      _watchedVideos.insert(0, id);
    });

    await _saveData();
  }

  List<Map<String, dynamic>> get _filteredVideos {
    final query = _searchController.text.trim().toLowerCase();

    return _videos.where((video) {
      final matchesSearch =
          video['title'].toString().toLowerCase().contains(query) ||
          video['description'].toString().toLowerCase().contains(query) ||
          video['category'].toString().toLowerCase().contains(query);

      final matchesAge =
          _selectedAge == 'Barchasi' || video['age'] == _selectedAge;

      final matchesCategory =
          _selectedCategory == 'Barchasi' ||
          video['category'] == _selectedCategory;

      bool matchesTab = true;

      if (_selectedTab == 'Saqlanganlar') {
        matchesTab = _savedVideos.contains(video['id']);
      } else if (_selectedTab == 'Ko‘rilganlar') {
        matchesTab = _watchedVideos.contains(video['id']);
      }

      return matchesSearch && matchesAge && matchesCategory && matchesTab;
    }).toList();
  }

  void _showVideoDetails(Map<String, dynamic> video) {
    final id = video['id'] as String;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final colors = Theme.of(sheetContext).colorScheme;

        return StatefulBuilder(
          builder: (context, updateSheet) {
            final isSaved = _savedVideos.contains(id);
            final isWatched = _watchedVideos.contains(id);

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: colors.outlineVariant,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Container(
                      width: double.infinity,
                      height: 150,
                      decoration: BoxDecoration(
                        color: (video['color'] as Color).withValues(
                          alpha: 0.12,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        video['icon'] as IconData,
                        size: 64,
                        color: video['color'] as Color,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      video['title'] as String,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      video['description'] as String,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _detailChip(
                          Icons.category_outlined,
                          video['category'] as String,
                        ),
                        _detailChip(
                          Icons.people_outline,
                          video['age'] as String,
                        ),
                        _detailChip(
                          Icons.schedule_outlined,
                          video['duration'] as String,
                        ),
                        _detailChip(
                          Icons.signal_cellular_alt,
                          video['level'] as String,
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest.withValues(
                          alpha: 0.55,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: colors.onSurfaceVariant,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Bu hozircha video katalogidagi namuna. '
                              'Haqiqiy videoni tomosha qilish imkoniyati '
                              'video manbasi ulangandan keyin qo‘shiladi.',
                              style: TextStyle(
                                fontSize: 12,
                                height: 1.5,
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              await _toggleSaved(id);
                              updateSheet(() {});
                            },
                            icon: Icon(
                              isSaved ? Icons.bookmark : Icons.bookmark_border,
                            ),
                            label: Text(isSaved ? 'Saqlangan' : 'Saqlash'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () async {
                              await _markAsWatched(id);
                              updateSheet(() {});
                            },
                            icon: Icon(
                              isWatched ? Icons.check_circle : Icons.done,
                            ),
                            label: Text(
                              isWatched
                                  ? 'Ko‘rilgan'
                                  : 'Ko‘rildi deb belgilash',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _detailChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14),
          const SizedBox(width: 5),
          Text(text, style: const TextStyle(fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF3468F5), Color(0xFF5B8CFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.play_circle_fill_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'BilimHub Video kutubxonasi',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          const Text(
            'Qiziqarli videolar orqali yangi bilimlarni kashf et!',
            style: TextStyle(color: Colors.white, fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _headerStat(
                Icons.video_library_outlined,
                '${_videos.length}',
                'Mavzu',
              ),
              const SizedBox(width: 22),
              _headerStat(
                Icons.bookmark_outline,
                '${_savedVideos.length}',
                'Saqlangan',
              ),
              const SizedBox(width: 22),
              _headerStat(
                Icons.check_circle_outline,
                '${_watchedVideos.length}',
                'Ko‘rilgan',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _headerStat(IconData icon, String value, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 19, color: Colors.white),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 10),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAgeFilters() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Yosh guruhini tanlang',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _ages.map((age) {
              final selected = _selectedAge == age;

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(age),
                  selected: selected,
                  onSelected: (_) {
                    setState(() => _selectedAge = age);
                  },
                  selectedColor: primaryColor.withValues(alpha: 0.15),
                  side: BorderSide(
                    color: selected
                        ? primaryColor
                        : Theme.of(context).colorScheme.outlineVariant,
                  ),
                  labelStyle: TextStyle(
                    color: selected
                        ? primaryColor
                        : Theme.of(context).colorScheme.onSurface,
                    fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 12,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildCategories() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Yo‘nalishlar',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _categories.map((category) {
              final selected = _selectedCategory == category;

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(category),
                  selected: selected,
                  onSelected: (_) {
                    setState(() => _selectedCategory = category);
                  },
                  selectedColor: primaryColor.withValues(alpha: 0.15),
                  checkmarkColor: primaryColor,
                  labelStyle: TextStyle(
                    color: selected
                        ? primaryColor
                        : Theme.of(context).colorScheme.onSurface,
                    fontSize: 12,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildTabs() {
    const tabs = ['Barchasi', 'Saqlanganlar', 'Ko‘rilganlar'];

    return Row(
      children: tabs.map((tab) {
        final selected = _selectedTab == tab;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 6),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                setState(() => _selectedTab = tab);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  color: selected
                      ? primaryColor
                      : Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    tab,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: selected
                          ? Colors.white
                          : Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildVideoCard(Map<String, dynamic> video) {
    final colors = Theme.of(context).colorScheme;
    final id = video['id'] as String;
    final isSaved = _savedVideos.contains(id);
    final isWatched = _watchedVideos.contains(id);
    final videoColor = video['color'] as Color;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _showVideoDetails(video),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: videoColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      video['icon'] as IconData,
                      size: 42,
                      color: videoColor,
                    ),
                    Positioned(
                      right: 6,
                      bottom: 6,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: videoColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          size: 17,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            video['category'] as String,
                            style: TextStyle(
                              color: videoColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        if (isWatched)
                          const Icon(
                            Icons.check_circle,
                            color: Colors.green,
                            size: 17,
                          ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      video['title'] as String,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      video['age'] as String,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.schedule,
                          size: 13,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          video['duration'] as String,
                          style: TextStyle(
                            fontSize: 10,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const Spacer(),
                        InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => _toggleSaved(id),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              isSaved ? Icons.bookmark : Icons.bookmark_border,
                              color: isSaved
                                  ? primaryColor
                                  : colors.onSurfaceVariant,
                              size: 21,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 45),
      child: Column(
        children: [
          Icon(
            Icons.video_library_outlined,
            size: 55,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 12),
          const Text(
            'Hozircha video topilmadi',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 6),
          Text(
            'Boshqa yo‘nalish yoki qidiruv so‘zini tanlang.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final videos = _filteredVideos;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Video kutubxonasi',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                children: [
                  _buildHeader(),
                  const SizedBox(height: 22),
                  TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Video yoki mavzuni qidiring...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                              icon: const Icon(Icons.close),
                            )
                          : null,
                      filled: true,
                      fillColor: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest
                          .withValues(alpha: 0.5),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  _buildAgeFilters(),
                  const SizedBox(height: 18),
                  _buildCategories(),
                  const SizedBox(height: 20),
                  _buildTabs(),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Video mavzulari',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        '${videos.length} ta',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (videos.isEmpty)
                    _buildEmptyState()
                  else
                    ...videos.map(
                      (video) => Padding(
                        padding: const EdgeInsets.only(bottom: 11),
                        child: _buildVideoCard(video),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
