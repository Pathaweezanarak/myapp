import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';



class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final videos = [
      'lib/videos/one1.mp4',
      'lib/videos/one2.mp4',
      'lib/videos/one3.mp4',
      'lib/videos/one4.mp4',
    ];

    return Scaffold(
      // พื้นหลังไล่เฉด + texture เบา ๆ
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0B0C10), Color(0xFF111318)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: PageView.builder(
          scrollDirection: Axis.vertical,
          itemCount: videos.length,
          itemBuilder: (_, i) => _VideoPage(
            videoPath: videos[i],
            title: 'Muay Thai Highlight #${i + 1}',
            author: 'By Nicknameza',
          ),
        ),
      ),
    );
  }
}

class _VideoPage extends StatefulWidget {
  const _VideoPage({
    required this.videoPath,
    required this.title,
    required this.author,
  });

  final String videoPath;
  final String title;
  final String author;

  @override
  State<_VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<_VideoPage> {
  VideoPlayerController? _c;
  bool _ready = false;
  bool _muted = false;

  // ขนาดสูงสุดของการ์ดวิดีโอ (ปรับได้)
  static const double kMaxW = 420;
  static const double kMaxH = 640;

  @override
  void initState() {
    super.initState();
    _c = VideoPlayerController.asset(widget.videoPath)
      ..initialize().then((_) {
        if (!mounted) return;
        setState(() => _ready = true);
        _c!
          ..setLooping(true)
          ..play();
      });
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  void _togglePlay() {
    if (_c == null) return;
    setState(() {
      _c!.value.isPlaying ? _c!.pause() : _c!.play();
    });
  }

  void _toggleMute() {
    if (_c == null) return;
    setState(() {
      _muted = !_muted;
      _c!.setVolume(_muted ? 0 : 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final card = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: kMaxW, maxHeight: kMaxH),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // วิดีโอเติมกรอบแบบ cover
            Positioned.fill(
              child: _ready
                  ? GestureDetector(
                      onTap: _togglePlay,
                      child: FittedBox(
                        fit: BoxFit.cover,
                        child: SizedBox(
                          width: _c!.value.size.width,
                          height: _c!.value.size.height,
                          child: VideoPlayer(_c!),
                        ),
                      ),
                    )
                  : const Center(child: CircularProgressIndicator()),
            ),

            // แถบไล่เฉดบน/ล่าง เพื่อให้อ่านตัวหนังสือชัด
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0.15),
                        Colors.transparent,
                        Colors.transparent,
                        Colors.black.withOpacity(0.35),
                      ],
                      stops: const [0.0, 0.25, 0.6, 1.0],
                    ),
                  ),
                ),
              ),
            ),

            Positioned(
              right: 12,
              top: 12,
              child: _GlassIconButton(
                icon: _muted ? Icons.volume_off : Icons.volume_up,
                onTap: _toggleMute,
              ),
            ),


            Positioned(
              right: 10,
              bottom: 90,
              child: Column(
                children: const [
                  _Action(icon: Icons.favorite, label: '1.2k'),
                  SizedBox(height: 14),
                  _Action(icon: Icons.comment, label: '86'),
                  SizedBox(height: 14),
                  _Action(icon: Icons.share, label: 'Share'),
                ],
              ),
            ),


            Positioned(
              left: 12,
              bottom: 70,
              right: 90, 
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                      shadows: [Shadow(blurRadius: 6, color: Colors.black)],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.author,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      shadows: [Shadow(blurRadius: 6, color: Colors.black54)],
                    ),
                  ),
                ],
              ),
            ),


            if (_ready)
              Positioned(
                left: 0,
                right: 0,
                bottom: 16,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: VideoProgressIndicator(
                      _c!,
                      allowScrubbing: true,
                      colors: const VideoProgressColors(
                        playedColor: Color(0xFF8B5CF6),
                        bufferedColor: Colors.white30,
                        backgroundColor: Colors.white24,
                      ),
                    ),
                  ),
                ),
              ),

 
            if (_c != null && !_c!.value.isPlaying)
              const Center(
                child: Icon(Icons.play_circle_fill,
                    color: Colors.white70, size: 84),
              ),
          ],
        ),
      ),
    );

    return SafeArea(
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(),
          child: DecoratedBox(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.45),
                  blurRadius: 28,
                  spreadRadius: 2,
                  offset: const Offset(0, 18),
                ),
              ],
              borderRadius: BorderRadius.circular(24),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.04),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.08),
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: card,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassIconButton extends StatelessWidget {
  const _GlassIconButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              border: Border.all(color: Colors.white.withOpacity(0.16)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.35),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: Colors.white, size: 26),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }
}