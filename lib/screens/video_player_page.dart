import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';

class VideoPlayerPage extends StatefulWidget {
  final String title;
  final String videoUrl;
  final String videoId;

  const VideoPlayerPage({
    super.key,
    required this.title,
    required this.videoUrl,
    required this.videoId,
  });

  @override
  State<VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage> {
  static const Color primaryColor = Color(0xFF3468F5);
  static const String historyKey = 'bilimhub_video_history';

  late VideoPlayerController _controller;

  bool _isInitialized = false;
  bool _hasError = false;
  bool _isSaving = false;
  bool _isCompleted = false;

  int _lastSavedSecond = -1;

  String get _progressKey => 'bilimhub_video_progress_${widget.videoId}';

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    try {
      final uri = Uri.parse(widget.videoUrl);

      if (!uri.hasScheme || (uri.scheme != 'https' && uri.scheme != 'http')) {
        throw Exception('Video manzili noto‘g‘ri.');
      }

      _controller = VideoPlayerController.networkUrl(uri);

      await _controller.initialize();

      if (!mounted) return;

      _controller.addListener(_videoListener);

      final preferences = await SharedPreferences.getInstance();
      final savedPosition = preferences.getInt(_progressKey) ?? 0;

      final duration = _controller.value.duration;
      final savedDuration = Duration(seconds: savedPosition);

      if (savedPosition > 0 &&
          savedDuration < duration &&
          duration.inSeconds - savedPosition > 2) {
        await _controller.seekTo(savedDuration);
      }

      if (!mounted) return;

      setState(() {
        _isInitialized = true;
      });

      await _controller.play();
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _hasError = true;
      });
    }
  }

  void _videoListener() {
    if (!_controller.value.isInitialized) return;

    final value = _controller.value;

    if (value.hasError) {
      if (mounted && !_hasError) {
        setState(() {
          _hasError = true;
        });
      }
      return;
    }

    final currentSecond = value.position.inSeconds;

    if (currentSecond != _lastSavedSecond) {
      _lastSavedSecond = currentSecond;
      _saveProgress(currentSecond);
    }

    if (value.isCompleted && !_isCompleted) {
      _isCompleted = true;
      _completeVideo();
    }

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _saveProgress(int seconds) async {
    if (_isSaving || seconds < 0) return;

    _isSaving = true;

    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setInt(_progressKey, seconds);
    } catch (_) {
      // Saqlashdagi vaqtinchalik xato ijroga xalaqit bermaydi.
    } finally {
      _isSaving = false;
    }
  }

  Future<void> _completeVideo() async {
    try {
      final preferences = await SharedPreferences.getInstance();

      final history = preferences.getStringList(historyKey) ?? [];

      history.remove(widget.videoId);
      history.insert(0, widget.videoId);

      await preferences.setStringList(historyKey, history.take(100).toList());

      await preferences.remove(_progressKey);
    } catch (_) {
      // Tarixni saqlashdagi xato ijroni to‘xtatmaydi.
    }
  }

  Future<void> _togglePlayback() async {
    if (!_isInitialized) return;

    if (_controller.value.isPlaying) {
      await _controller.pause();
    } else {
      if (_controller.value.isCompleted) {
        await _controller.seekTo(Duration.zero);
        _isCompleted = false;
      }

      await _controller.play();
    }
  }

  Future<void> _seekRelative(int seconds) async {
    if (!_isInitialized) return;

    final currentPosition = _controller.value.position;
    final duration = _controller.value.duration;

    var newPosition = currentPosition + Duration(seconds: seconds);

    if (newPosition < Duration.zero) {
      newPosition = Duration.zero;
    }

    if (newPosition > duration) {
      newPosition = duration;
    }

    await _controller.seekTo(newPosition);

    if (newPosition < duration) {
      _isCompleted = false;
    }
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:'
          '${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}';
    }

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  Future<void> _closePlayer() async {
    if (_isInitialized) {
      await _saveProgress(_controller.value.position.inSeconds);
    }

    if (!mounted) return;

    Navigator.of(context).pop(_isCompleted);
  }

  @override
  void dispose() {
    if (_isInitialized) {
      _controller.removeListener(_videoListener);
    }

    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _closePlayer();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF6F8FC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          foregroundColor: Colors.black87,
          title: Text(
            widget.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _closePlayer,
          ),
        ),
        body: SafeArea(child: _buildBody()),
      ),
    );
  }

  Widget _buildBody() {
    if (_hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.redAccent,
              ),
              const SizedBox(height: 16),
              const Text(
                'Videoni yuklab bo‘lmadi',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Internet aloqasini va video manzilini tekshiring.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _hasError = false;
                    _isInitialized = false;
                  });

                  _initializePlayer();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Qayta urinish'),
              ),
            ],
          ),
        ),
      );
    }

    if (!_isInitialized) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: primaryColor),
            SizedBox(height: 16),
            Text('Video yuklanmoqda...'),
          ],
        ),
      );
    }

    final value = _controller.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),

        AspectRatio(
          aspectRatio: value.aspectRatio > 0 ? value.aspectRatio : 16 / 9,
          child: Container(
            color: Colors.black,
            child: VideoPlayer(_controller),
          ),
        ),

        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          child: Text(
            widget.title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Text(
                _formatDuration(value.position),
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
              Expanded(
                child: Slider(
                  activeColor: primaryColor,
                  inactiveColor: Colors.black12,
                  min: 0,
                  max: value.duration.inMilliseconds.toDouble().clamp(
                    1,
                    double.infinity,
                  ),
                  value: value.position.inMilliseconds.toDouble().clamp(
                    0,
                    value.duration.inMilliseconds.toDouble(),
                  ),
                  onChanged: (position) {
                    _controller.seekTo(
                      Duration(milliseconds: position.round()),
                    );
                  },
                ),
              ),
              Text(
                _formatDuration(value.duration),
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: () => _seekRelative(-10),
              icon: const Icon(Icons.replay_10),
              iconSize: 34,
            ),
            const SizedBox(width: 20),
            Container(
              decoration: const BoxDecoration(
                color: primaryColor,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                onPressed: _togglePlayback,
                icon: Icon(
                  value.isPlaying ? Icons.pause : Icons.play_arrow,
                  color: Colors.white,
                ),
                iconSize: 36,
              ),
            ),
            const SizedBox(width: 20),
            IconButton(
              onPressed: () => _seekRelative(10),
              icon: const Icon(Icons.forward_10),
              iconSize: 34,
            ),
          ],
        ),

        const SizedBox(height: 24),

        if (_isCompleted)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Video yakunlandi va ko‘rish tarixiga saqlandi.',
                    style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Video jarayoni avtomatik saqlanadi. '
              'Keyingi safar oxirgi joyidan davom ettirishingiz mumkin.',
              style: TextStyle(color: Colors.black54, fontSize: 13),
            ),
          ),
      ],
    );
  }
}
