import 'package:flutter/material.dart';

import '../services/youtube_video_search_service.dart';

class YouTubeVideoSearchSelection {
  final YouTubeVideoSearchResult video;
  final String searchLanguage;

  const YouTubeVideoSearchSelection({
    required this.video,
    required this.searchLanguage,
  });
}

class YouTubeVideoSearchPage extends StatefulWidget {
  const YouTubeVideoSearchPage({super.key});

  @override
  State<YouTubeVideoSearchPage> createState() => _YouTubeVideoSearchPageState();
}

class _YouTubeVideoSearchPageState extends State<YouTubeVideoSearchPage> {
  static const Color primaryColor = Color(0xFF3468F5);

  final YouTubeVideoSearchService _service = YouTubeVideoSearchService();
  final TextEditingController _searchController = TextEditingController();

  List<YouTubeVideoSearchResult> _videos = [];

  String? _nextPageToken;
  String? _errorMessage;

  int _totalResults = 0;
  int _requestVersion = 0;

  bool _isLoading = false;
  bool _isLoadingMore = false;

  String _language = 'uz';

  @override
  void dispose() {
    _requestVersion++;
    _searchController.dispose();
    super.dispose();
  }

  void _resetSearchState() {
    _requestVersion++;

    setState(() {
      _videos = [];
      _nextPageToken = null;
      _errorMessage = null;
      _totalResults = 0;
      _isLoading = false;
      _isLoadingMore = false;
    });
  }

  Future<void> _search() async {
    if (_isLoading) return;

    final query = _searchController.text.trim();

    if (query.length < 2 || query.length > 100) {
      setState(() {
        _videos = [];
        _nextPageToken = null;
        _totalResults = 0;
        _errorMessage = query.length < 2
            ? 'Kamida 2 ta belgi kiriting.'
            : 'Qidiruv matni 100 belgidan oshmasligi kerak.';
      });
      return;
    }

    FocusScope.of(context).unfocus();

    final requestVersion = ++_requestVersion;
    final searchLanguage = _language;

    setState(() {
      _isLoading = true;
      _isLoadingMore = false;
      _errorMessage = null;
      _videos = [];
      _nextPageToken = null;
      _totalResults = 0;
    });

    try {
      final response = await _service.search(
        query: query,
        language: searchLanguage,
        maxResults: 10,
      );

      if (!mounted || requestVersion != _requestVersion) return;

      setState(() {
        _videos = response.videos;
        _totalResults = response.totalResults;
        _nextPageToken = response.nextPageToken;
      });
    } on YouTubeVideoSearchException catch (error) {
      if (!mounted || requestVersion != _requestVersion) return;

      setState(() {
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted || requestVersion != _requestVersion) return;

      setState(() {
        _errorMessage = 'Qidiruvda kutilmagan xatolik yuz berdi.';
      });
    } finally {
      if (mounted && requestVersion == _requestVersion) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadMore() async {
    final pageToken = _nextPageToken;

    if (pageToken == null || _isLoadingMore || _isLoading) return;

    final requestVersion = _requestVersion;
    final query = _searchController.text.trim();
    final searchLanguage = _language;

    setState(() {
      _isLoadingMore = true;
      _errorMessage = null;
    });

    try {
      final response = await _service.search(
        query: query,
        language: searchLanguage,
        maxResults: 10,
        pageToken: pageToken,
      );

      if (!mounted || requestVersion != _requestVersion) return;

      setState(() {
        _videos.addAll(response.videos);
        _totalResults = response.totalResults;
        _nextPageToken = response.nextPageToken;
      });
    } on YouTubeVideoSearchException catch (error) {
      if (!mounted || requestVersion != _requestVersion) return;

      setState(() {
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted || requestVersion != _requestVersion) return;

      setState(() {
        _errorMessage = 'Keyingi videolarni yuklashda xatolik yuz berdi.';
      });
    } finally {
      if (mounted && requestVersion == _requestVersion) {
        setState(() {
          _isLoadingMore = false;
        });
      }
    }
  }

  void _clearSearch() {
    _searchController.clear();
    FocusScope.of(context).unfocus();
    _resetSearchState();
  }

  void _changeLanguage(String language) {
    if (language == _language) return;

    setState(() {
      _language = language;
      _videos = [];
      _nextPageToken = null;
      _errorMessage = null;
      _totalResults = 0;
      _isLoading = false;
      _isLoadingMore = false;
      _requestVersion++;
    });
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Sana ko‘rsatilmagan';

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year;

    return '$day.$month.$year';
  }

  void _selectVideo(YouTubeVideoSearchResult video) {
    Navigator.pop(
      context,
      YouTubeVideoSearchSelection(video: video, searchLanguage: _language),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      appBar: AppBar(
        title: const Text(
          'YouTube’dan video qidirish',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF172033),
        elevation: 0,
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _search(),
                  decoration: InputDecoration(
                    hintText: 'Masalan: Python darslari',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      tooltip: 'Tozalash',
                      onPressed: _clearSearch,
                      icon: const Icon(Icons.close),
                    ),
                    filled: true,
                    fillColor: const Color(0xFFF6F8FC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text(
                      'Qidiruv tili:',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'uz', label: Text('O‘zbek')),
                          ButtonSegment(value: 'ru', label: Text('Русский')),
                          ButtonSegment(value: 'en', label: Text('English')),
                        ],
                        selected: {_language},
                        onSelectionChanged: (selection) {
                          _changeLanguage(selection.first);
                        },
                        showSelectedIcon: false,
                        style: const ButtonStyle(
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _isLoading ? null : _search,
                    icon: const Icon(Icons.search),
                    label: const Text('Videolarni qidirish'),
                    style: FilledButton.styleFrom(
                      backgroundColor: primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _buildResults()),
        ],
      ),
    );
  }

  Widget _buildResults() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: primaryColor),
      );
    }

    if (_errorMessage != null && _videos.isEmpty) {
      return _buildMessage(icon: Icons.error_outline, message: _errorMessage!);
    }

    if (_videos.isEmpty) {
      return _buildMessage(
        icon: Icons.ondemand_video_outlined,
        message: 'YouTube’dan kerakli videoni qidiring.',
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Qidiruv natijalari',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                'Topildi: $_totalResults',
                style: const TextStyle(color: Colors.black54),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            itemCount: _videos.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final video = _videos[index];
              return _buildVideoCard(video);
            },
          ),
        ),
        if (_errorMessage != null)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              _errorMessage!,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        if (_nextPageToken != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _isLoadingMore ? null : _loadMore,
                child: _isLoadingMore
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Yana videolarni yuklash'),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildVideoCard(YouTubeVideoSearchResult video) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _selectVideo(video),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: video.thumbnailUrl == null
                      ? _thumbnailFallback()
                      : Image.network(
                          video.thumbnailUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _thumbnailFallback(),
                        ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                video.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                video.channelTitle,
                style: const TextStyle(color: Colors.black54, fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                'Joylangan: ${_formatDate(video.publishedAt)}',
                style: const TextStyle(color: Colors.black45, fontSize: 12),
              ),
              if (video.description.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  video.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, color: Colors.black87),
                ),
              ],
              const SizedBox(height: 10),
              const Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'Tanlash',
                    style: TextStyle(
                      color: primaryColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(width: 5),
                  Icon(Icons.arrow_forward, size: 17, color: primaryColor),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _thumbnailFallback() {
    return Container(
      color: const Color(0xFFE9EDF5),
      child: const Center(
        child: Icon(
          Icons.ondemand_video_outlined,
          size: 48,
          color: Colors.black38,
        ),
      ),
    );
  }

  Widget _buildMessage({required IconData icon, required String message}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: Colors.black38),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
