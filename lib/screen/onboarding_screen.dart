import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import 'login_screen.dart';       // ✅ เปลี่ยนให้ไปหน้า Login หลังจบ
// ถ้าใช้ Navbar เฉพาะตอนล็อกอินแล้ว จะไม่ import Navbar ที่นี่

class AppColors {
  static const backgroundTop = Color(0xFF0D0F14);
  static const backgroundBottom = Color(0xFF0A0B0E);
  static const primary = Color(0xFF8B5CF6);
  static const accent = Color(0xFF22D3EE);
  static const text = Colors.white;
  static const subtext = Colors.white70;
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _outer = PageController();
  int _index = 0;

  final pages = const [
    _OnbData(
      image: 'lib/images/rt.png',
      title: 'This is Rodtang',
      body: 'ONE Championship Muay Thai Flyweight World Champion',
      video: 'lib/videos/one1.mp4',
    ),
    _OnbData(
      image: 'lib/images/nb2.png',
      title: 'This is Nabil Anane',
      body: 'ONE Championship Muay Thai Bantamweight World Champion',
      video: 'lib/videos/nb.mp4',
    ),
    _OnbData(
      image: 'lib/images/nameone.png',
      title: 'This is Mee Pathawee',
      body: 'ONE Championship Muay Thai World Champion Two Bantamweight belts',
      video: 'lib/videos/onenick.MOV',
    ),
  ];

  @override
  void didChangeDependencies() {
    for (final p in pages) {
      precacheImage(AssetImage(p.image), context);
    }
    super.didChangeDependencies();
  }

  // ✅ ใช้คีย์เดียวกับ main/_RootGate: onboarding_seen_v1
  Future<void> _finish() async {
    final pref = await SharedPreferences.getInstance();
    await pref.setBool('onboarding_seen_v1', true);
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  void _next() {
    if (_index < pages.length - 1) {
      _outer.nextPage(duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
    } else {
      _finish();
    }
  }

  void _prev() {
    if (_index > 0) {
      _outer.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_index > 0) {
          _prev();
          return false;
        }
        return true;
      },
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.backgroundTop, AppColors.backgroundBottom],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Stack(
            children: [
              PageView.builder(
                controller: _outer,
                onPageChanged: (i) => setState(() => _index = i),
                itemCount: pages.length,
                allowImplicitScrolling: true,
                physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                itemBuilder: (_, i) => _VerticalSlide(
                  key: ValueKey('v$i'),
                  data: pages[i],
                  onNext: _next,
                  onBack: i == 0 ? null : _prev, // หน้าแรกซ่อน Back
                  isLast: i == pages.length - 1,
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SizedBox(width: 64),
                      _PurpleDots(count: pages.length, index: _index),
                      TextButton(
                        onPressed: _finish, // ✅ Skip → ไป Login เหมือนกัน
                        style: TextButton.styleFrom(foregroundColor: AppColors.subtext),
                        child: const Text('Skip'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnbData {
  final String image, title, body, video;
  const _OnbData({required this.image, required this.title, required this.body, required this.video});
}

class _VerticalSlide extends StatefulWidget {
  final _OnbData data;
  final VoidCallback onNext;
  final VoidCallback? onBack; // null = ซ่อน Back
  final bool isLast;
  const _VerticalSlide({super.key, required this.data, required this.onNext, required this.onBack, required this.isLast});

  @override
  State<_VerticalSlide> createState() => _VerticalSlideState();
}

class _VerticalSlideState extends State<_VerticalSlide> with AutomaticKeepAliveClientMixin<_VerticalSlide> {
  final _inner = PageController();
  VideoPlayerController? _vc;
  int _innerIndex = 0;
  String? _videoError;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _warmUpVideo();
  }

  Future<void> _warmUpVideo() async {
    try {
      final c = VideoPlayerController.asset(widget.data.video);
      await c.initialize();
      await c.setLooping(true);
      await c.setVolume(0.0);
      if (mounted) setState(() => _vc = c);
    } catch (e) {
      if (mounted) setState(() => _videoError = '$e');
    }
  }

  @override
  void dispose() {
    _vc?.dispose();
    _inner.dispose();
    super.dispose();
  }

  Future<void> _playIfReady() async {
    if (_vc == null) await _warmUpVideo();
    if (_vc != null && _vc!.value.isInitialized) {
      await _vc!.play();
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return PageView(
      controller: _inner,
      scrollDirection: Axis.vertical,
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      onPageChanged: (i) async {
        setState(() => _innerIndex = i);
        if (i == 1) {
          await _playIfReady();
        } else {
          _vc?.pause();
        }
      },
      children: [
        Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(widget.data.image, fit: BoxFit.cover),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black.withOpacity(0.05), Colors.black.withOpacity(0.55)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: _GlassBottomCard(
                title: widget.data.title,
                body: widget.data.body,
                nextText: widget.isLast ? 'Get Started' : 'Next',
                onNext: widget.onNext,
                backText: 'Back',
                onBack: widget.onBack, // null = ซ่อนปุ่ม Back
              ),
            ),
            SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: AnimatedOpacity(
                    opacity: _innerIndex == 0 ? 1 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.subtext, size: 28),
                  ),
                ),
              ),
            ),
          ],
        ),
        Stack(
          fit: StackFit.expand,
          children: [
            if (_videoError != null)
              Center(child: Text('เล่นวิดีโอไม่ได้: $_videoError', style: const TextStyle(color: Colors.white), textAlign: TextAlign.center))
            else if (_vc == null || !_vc!.value.isInitialized)
              const Center(child: CircularProgressIndicator())
            else
              Container(
                color: Colors.black,
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(width: _vc!.value.size.width, height: _vc!.value.size.height, child: VideoPlayer(_vc!)),
                ),
              ),
            SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: const Icon(Icons.keyboard_arrow_up_rounded, color: AppColors.subtext, size: 28),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _GlassBottomCard extends StatelessWidget {
  final String title, body;
  final String nextText, backText;
  final VoidCallback onNext;
  final VoidCallback? onBack; // null = ซ่อน Back

  const _GlassBottomCard({
    super.key,
    required this.title,
    required this.body,
    required this.nextText,
    required this.backText,
    required this.onNext,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final hasBack = onBack != null;

    return Container(
      margin: const EdgeInsets.only(left: 16, right: 16, bottom: 22),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Colors.white.withOpacity(0.12)),
              boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 24, offset: Offset(0, 14))],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.text, fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: 0.2)),
                const SizedBox(height: 10),
                Text(body, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.subtext, fontSize: 14, height: 1.5)),
                const SizedBox(height: 16),
                if (!hasBack)
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: onNext,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      child: Text(nextText),
                    ),
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: onBack,
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.primary, width: 1.6),
                            foregroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: Text(backText),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: onNext,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: Text(nextText),
                        ),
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

class _PurpleDots extends StatelessWidget {
  final int count, index;
  const _PurpleDots({super.key, required this.count, required this.index});
  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(
        count,
        (i) {
          final active = i == index;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: active ? 22 : 8,
            height: 8,
            margin: const EdgeInsets.symmetric(horizontal: 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: active ? const LinearGradient(colors: [AppColors.primary, AppColors.accent]) : null,
              color: active ? null : Colors.white24,
              boxShadow: active ? const [BoxShadow(color: AppColors.primary, blurRadius: 12, spreadRadius: 0.5)] : null,
            ),
          );
        },
      ),
    );
  }
}
