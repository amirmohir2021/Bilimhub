import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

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

  VideoPlayerController? _mp4Controller;
  YoutubePlayerController? _youtubeController;

  StreamSubscription<YoutubeVideoState>? _youtubePositionSubscription;
  StreamSubscription<YoutubePlayerValue>? _youtubeValueSubscription;

  bool _isInitialized = false;
  bool _hasError = false;
  bool _isSaving = false;
  bool _isCompleted = false;
  bool _isClosing = false;
  bool _youtubeIsPlaying = false;

  int _lastSavedSecond = -1;

  Duration _youtubePosition = Duration.zero;
  Duration _youtubeDuration = Duration.zero;

  String get _progressKey => 'bilimhub_video_progress_${widget.videoId}';

  bool get _isYouTube => _extractYouTubeVideoId(widget.videoUrl) != null;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  String? _extractYouTubeVideoId(String url) {
    final uri = Uri.tryParse(url.trim());

    if (uri == null || !uri.hasScheme) return null;

    final host = uri.host.toLowerCase();

    final isYouTubeHost =
        host == 'youtu.be' ||
        host.endsWith('.youtu.be') ||
        host == 'youtube.com' ||
        host.endsWith('.youtube.com') ||
        host == 'youtube-nocookie.com' ||
        host.endsWith('.youtube-nocookie.com');

    if (!isYouTubeHost) return null;

    String? videoId;

    if (host == 'youtu.be' || host.endsWith('.youtu.be')) {
      if (uri.pathSegments.isNotEmpty) {
        videoId = uri.pathSegments.first;
      }
    } else if (uri.pathSegments.isNotEmpty) {
      final firstSegment = uri.pathSegments.first;

      if (firstSegment == 'watch') {
        videoId = uri.queryParameters['v'];
      } else if (['embed', 'shorts', 'live', 'v'].contains(firstSegment) &&
          uri.pathSegments.length > 1) {
        videoId = uri.pathSegments[1];
      }
    } else {
      videoId = uri.queryParameters['v'];
    }

    if (videoId == null || !RegExp(r'^[a-zA-Z0-9_-]{11}$').hasMatch(videoId)) {
      return null;
    }

    return videoId;
  }

  Future<void> _initializePlayer() async {
    try {
      if (_isYouTube) {
        await _initializeYouTube();
      } else {
        await _initializeMp4();
      }
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _hasError = true;
        _isInitialized = false;
      });
    }
  }

  Future<void> _initializeMp4() async {
    final uri = Uri.tryParse(widget.videoUrl.trim());

    if (uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      throw Exception('Video manzili noto‘g‘ri.');
    }

    final controller = VideoPlayerController.networkUrl(uri);
    _mp4Controller = controller;

    await controller.initialize();

    if (!mounted) return;

    controller.addListener(_videoListener);

    final preferences = await SharedPreferences.getInstance();
    final savedPosition = preferences.getInt(_progressKey) ?? 0;

    final duration = controller.value.duration;
    final savedDuration = Duration(seconds: savedPosition);

    if (savedPosition > 0 &&
        savedDuration < duration &&
        duration.inSeconds - savedPosition > 2) {
      await controller.seekTo(savedDuration);
    }

    if (!mounted) return;

    setState(() {
      _isInitialized = true;
      _hasError = false;
    });

    await controller.play();
  }

  Future<void> _initializeYouTube() async {
    final videoId = _extractYouTubeVideoId(widget.videoUrl);

    if (videoId == null) {
      throw Exception('YouTube video havolasi noto‘g‘ri.');
    }

    final preferences = await SharedPreferences.getInstance();
    final savedPosition = preferences.getInt(_progressKey) ?? 0;

    final controller = YoutubePlayerController.fromVideoId(
      videoId: videoId,
      autoPlay: true,
      startSeconds: savedPosition > 0 ? savedPosition.toDouble() : null,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        strictRelatedVideos: true,
        privacyEnhancedMode: true,
        interfaceLanguage: 'uz',
        videoStateUpdateInterval: 500,
      ),
    );

    _youtubeController = controller;

    _youtubePositionSubscription = controller.videoStateStream.listen(
      _onYoutubePositionChanged,
    );

    _youtubeValueSubscription = controller.stream.listen(
      _onYoutubeValueChanged,
    );

    if (!mounted) return;

    setState(() {
      _isInitialized = true;
      _hasError = false;
    });
  }

  void _onYoutubePositionChanged(YoutubeVideoState state) {
    _youtubePosition = state.position;

    if (_youtubePosition.inSeconds != _lastSavedSecond) {
      _lastSavedSecond = _youtubePosition.inSeconds;
      _saveProgress(_youtubePosition.inSeconds);
    }

    if (mounted) {
      setState(() {});
    }
  }

  void _onYoutubeValueChanged(YoutubePlayerValue value) {
    _youtubeDuration = value.metaData.duration;
    _youtubeIsPlaying = value.playerState == PlayerState.playing;

    if (value.hasError) {
      if (mounted && !_hasError) {
        setState(() {
          _hasError = true;
        });
      }
      return;
    }

    if (value.playerState == PlayerState.ended && !_isCompleted) {
      _isCompleted = true;
      _completeVideo();
    }

    if (mounted) {
      setState(() {});
    }
  }

  void _videoListener() {
    final controller = _mp4Controller;

    if (controller == null || !controller.value.isInitialized) {
      return;
    }

    final value = controller.value;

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
      // Saqlashdagi xato ijroga xalaqit bermaydi.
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
      // Tarixni saqlashdagi xato ijroga xalaqit bermaydi.
    }

    if (mounted) {
      setState(() {});
    }
  }

  Duration get _currentPosition {
    if (_isYouTube) return _youtubePosition;

    return _mp4Controller?.value.position ?? Duration.zero;
  }

  Duration get _currentDuration {
    if (_isYouTube) return _youtubeDuration;

    return _mp4Controller?.value.duration ?? Duration.zero;
  }

  bool get _isPlaying {
    if (_isYouTube) return _youtubeIsPlaying;

    return _mp4Controller?.value.isPlaying ?? false;
  }

  Future<void> _togglePlayback() async {
    if (!_isInitialized || _hasError) return;

    if (_isYouTube) {
      final controller = _youtubeController;
      if (controller == null) return;

      if (_youtubeIsPlaying) {
        await controller.pauseVideo();
      } else {
        if (_isCompleted) {
          await controller.seekTo(seconds: 0);
          _isCompleted = false;
        }

        await controller.playVideo();
      }
    } else {
      final controller = _mp4Controller;
      if (controller == null) return;

      if (controller.value.isPlaying) {
        await controller.pause();
      } else {
        if (controller.value.isCompleted) {
          await controller.seekTo(Duration.zero);
          _isCompleted = false;
        }

        await controller.play();
      }
    }

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _seekTo(Duration position) async {
    final duration = _currentDuration;

    var newPosition = position;

    if (newPosition < Duration.zero) {
      newPosition = Duration.zero;
    }

    if (duration > Duration.zero && newPosition > duration) {
      newPosition = duration;
    }

    if (_isYouTube) {
      await _youtubeController?.seekTo(
        seconds: newPosition.inMilliseconds / 1000,
        allowSeekAhead: true,
      );
    } else {
      await _mp4Controller?.seekTo(newPosition);
    }

    if (newPosition < duration) {
      _isCompleted = false;
    }
  }

  Future<void> _seekRelative(int seconds) async {
    if (!_isInitialized) return;

    await _seekTo(_currentPosition + Duration(seconds: seconds));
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
    if (_isClosing) return;

    _isClosing = true;

    if (_isInitialized && !_isCompleted) {
      if (_isYouTube) {
        try {
          final position = await _youtubeController?.currentTime;

          if (position != null) {
            await _saveProgress(position.floor());
          }
        } catch (_) {
          await _saveProgress(_youtubePosition.inSeconds);
        }
      } else {
        await _saveProgress(_currentPosition.inSeconds);
      }
    }

    if (!mounted) return;

    Navigator.of(context).pop(_isCompleted);
  }

  Future<void> _retry() async {
    final oldMp4 = _mp4Controller;
    final oldYouTube = _youtubeController;

    oldMp4?.removeListener(_videoListener);
    await oldMp4?.dispose();

    await _youtubePositionSubscription?.cancel();
    await _youtubeValueSubscription?.cancel();

    if (oldYouTube != null) {
      await oldYouTube.close();
    }

    _mp4Controller = null;
    _youtubeController = null;
    _youtubePositionSubscription = null;
    _youtubeValueSubscription = null;

    _lastSavedSecond = -1;
    _youtubePosition = Duration.zero;
    _youtubeDuration = Duration.zero;
    _youtubeIsPlaying = false;
    _isCompleted = false;
    _isInitialized = false;
    _hasError = false;

    if (mounted) {
      setState(() {});
    }

    await _initializePlayer();
  }

  @override
  void dispose() {
    _mp4Controller?.removeListener(_videoListener);
    _mp4Controller?.dispose();

    _youtubePositionSubscription?.cancel();
    _youtubeValueSubscription?.cancel();

    final youtubeController = _youtubeController;
    if (youtubeController != null) {
      unawaited(youtubeController.close());
    }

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
                'Internet aloqasini, video manzilini va '
                'YouTube videoning joylashtirishga ruxsatini tekshiring.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _retry,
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

    final duration = _currentDuration;
    final position = _currentPosition;

    final maxMilliseconds = duration.inMilliseconds > 0
        ? duration.inMilliseconds.toDouble()
        : 1.0;

    final currentMilliseconds = position.inMilliseconds.toDouble().clamp(
      0.0,
      maxMilliseconds,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),

        AspectRatio(
          aspectRatio: 16 / 9,
          child: Container(
            color: Colors.black,
            child: _isYouTube
                ? YoutubePlayer(
                    controller: _youtubeController!,
                    autoFullScreen: true,
                  )
                : AspectRatio(
                    aspectRatio: _mp4Controller!.value.aspectRatio > 0
                        ? _mp4Controller!.value.aspectRatio
                        : 16 / 9,
                    child: VideoPlayer(_mp4Controller!),
                  ),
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
                _formatDuration(position),
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
              Expanded(
                child: Slider(
                  activeColor: primaryColor,
                  inactiveColor: Colors.black12,
                  min: 0,
                  max: maxMilliseconds,
                  value: currentMilliseconds,
                  onChanged: duration > Duration.zero
                      ? (value) {
                          _seekTo(Duration(milliseconds: value.round()));
                        }
                      : null,
                ),
              ),
              Text(
                _formatDuration(duration),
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
                  _isPlaying ? Icons.pause : Icons.play_arrow,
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
