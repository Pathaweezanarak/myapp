import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../services/auth_service.dart';
import 'navbar_screen.dart';
import 'register_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  late VideoPlayerController _vc;
  bool _inited = false;

  bool _loadingEmail = false;
  bool _loadingGithub = false;
  bool _loadingFacebook = false;
  bool _loadingGuest = false;

  // 👇 เพิ่มตัวแปรควบคุมโชว์/ซ่อนรหัสผ่าน
  bool _obscurePwd = true;

  @override
  void initState() {
    super.initState();
    _vc = VideoPlayerController.asset('lib/videos/one1.mp4')
      ..initialize().then((_) {
        _vc
          ..setLooping(true)
          ..setVolume(0)
          ..play();
        if (mounted) setState(() => _inited = true);
      });
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _vc.dispose();
    super.dispose();
  }

  // ---------------- Helpers ----------------
  void _stopLoaders() {
    if (!mounted) return;
    setState(() {
      _loadingEmail = false;
      _loadingGithub = false;
      _loadingFacebook = false;
      _loadingGuest = false;
    });
  }

  bool _isUserCanceled(FirebaseAuthException e) {
    const cancelCodes = {
      'popup-closed-by-user', // web
      'web-context-canceled', // web
      'canceled',             // android/ios generic
      'sign_in_canceled',
      'ERROR_CANCELLED',
    };
    return cancelCodes.contains(e.code);
  }

  Widget _socialButton({
    required Color bg,
    required Color fg,
    required Widget icon,
    required String label,
    required VoidCallback? onPressed,
    bool loading = false,
    BorderSide? border,
  }) {
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
    final child = loading
        ? const SizedBox(
            width: 20, height: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
          )
        : Text(label, style: TextStyle(color: fg, fontSize: 16, fontWeight: FontWeight.w600));
    final style = border == null
        ? ElevatedButton.styleFrom(backgroundColor: bg, shape: shape, minimumSize: const Size.fromHeight(52))
        : OutlinedButton.styleFrom(
            foregroundColor: fg,
            backgroundColor: bg,
            side: border,
            shape: shape,
            minimumSize: const Size.fromHeight(52),
          );

    final btn = border == null
        ? ElevatedButton.icon(onPressed: onPressed, style: style, icon: icon, label: child)
        : OutlinedButton.icon(onPressed: onPressed, style: style, icon: icon, label: child);

    return btn;
  }

  Widget _orDivider(String text) => Row(
        children: [
          const Expanded(child: Divider(color: Colors.white24, thickness: 1)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(text, style: const TextStyle(color: Colors.white60)),
          ),
          const Expanded(child: Divider(color: Colors.white24, thickness: 1)),
        ],
      );
  // -----------------------------------------

  // ---------------- Actions ----------------
  Future<void> _handleEmailLogin() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loadingEmail = true);
    try {
      await AuthService.login(email: _email.text.trim(), password: _password.text);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const NavbarScreen()));
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_friendlyError(e))));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('ล็อกอินไม่สำเร็จ: $e')));
    } finally {
      if (mounted) setState(() => _loadingEmail = false);
    }
  }

  Future<void> _handleGithubLogin() async {
    setState(() => _loadingGithub = true);
    try {
      final future = kIsWeb
          ? FirebaseAuth.instance.signInWithPopup(GithubAuthProvider())
          : FirebaseAuth.instance.signInWithProvider(GithubAuthProvider());
      await future.timeout(const Duration(seconds: 60));
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const NavbarScreen()));
    } on TimeoutException {
      _stopLoaders();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('หมดเวลาเชื่อมต่อ โปรดลองใหม่')));
    } on FirebaseAuthException catch (e) {
      _stopLoaders();
      if (!mounted) return;
      if (_isUserCanceled(e)) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ยกเลิกการเข้าสู่ระบบ')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('GitHub login failed: ${e.code}')));
      }
    } catch (e) {
      _stopLoaders();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('เกิดข้อผิดพลาด: $e')));
    }
  }

  Future<void> _handleFacebookLogin() async {
    setState(() => _loadingFacebook = true);
    try {
      final future = kIsWeb
          ? FirebaseAuth.instance.signInWithPopup(FacebookAuthProvider())
          : FirebaseAuth.instance.signInWithProvider(FacebookAuthProvider());
      await future.timeout(const Duration(seconds: 60));
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const NavbarScreen()));
    } on TimeoutException {
      _stopLoaders();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('หมดเวลาเชื่อมต่อ โปรดลองใหม่')));
    } on FirebaseAuthException catch (e) {
      _stopLoaders();
      if (!mounted) return;
      if (_isUserCanceled(e)) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ยกเลิกการเข้าสู่ระบบ')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Facebook login failed: ${e.code}')));
      }
    } catch (e) {
      _stopLoaders();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('เกิดข้อผิดพลาด: $e')));
    }
  }

  Future<void> _handleAnonymousLogin() async {
    setState(() => _loadingGuest = true);
    try {
      await FirebaseAuth.instance.signInAnonymously().timeout(const Duration(seconds: 30));
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const NavbarScreen()));
    } on TimeoutException {
      _stopLoaders();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('หมดเวลาเชื่อมต่อ โปรดลองใหม่')));
    } on FirebaseAuthException catch (e) {
      _stopLoaders();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Guest login failed: ${e.code}')));
    } catch (e) {
      _stopLoaders();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('เกิดข้อผิดพลาด: $e')));
    }
  }
  // -----------------------------------------

  String _friendlyError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'ไม่พบบัญชีนี้';
      case 'wrong-password':
        return 'รหัสผ่านไม่ถูกต้อง';
      case 'invalid-email':
        return 'อีเมลไม่ถูกต้อง';
      case 'too-many-requests':
        return 'พยายามบ่อยเกินไป โปรดลองใหม่ภายหลัง';
      case 'operation-not-allowed':
        return 'ยังไม่เปิด Email/Password ใน Firebase Console';
      default:
        return 'เกิดข้อผิดพลาด (${e.code})';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_inited)
            IgnorePointer(
              ignoring: true,
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _vc.value.size.width,
                  height: _vc.value.size.height,
                  child: VideoPlayer(_vc),
                ),
              ),
            )
          else
            const ColoredBox(color: Color(0xFF0D0F14)),

          // ไล่สีทับให้มองเห็นฟอร์มชัดขึ้น
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xAA000000), Color(0x66000000)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.35),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white10),
                      boxShadow: const [BoxShadow(blurRadius: 20, color: Colors.black26)],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(22, 28, 22, 22),
                      child: Form(
                        key: _form,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'เข้าสู่ระบบ',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 22),

                            // Email
                            TextFormField(
                              controller: _email,
                              keyboardType: TextInputType.emailAddress,
                              style: const TextStyle(color: Colors.white),
                              decoration: _input('อีเมล', Icons.email_outlined),
                              validator: (v) =>
                                  (v == null || !v.contains('@')) ? 'กรอกอีเมลให้ถูกต้อง' : null,
                            ),
                            const SizedBox(height: 12),

                            // Password + 👁️ ปุ่มลูกตา
                            TextFormField(
                              controller: _password,
                              obscureText: _obscurePwd,
                              style: const TextStyle(color: Colors.white),
                              decoration: _input('รหัสผ่าน', Icons.lock_outline_rounded).copyWith(
                                suffixIcon: IconButton(
                                  onPressed: () => setState(() => _obscurePwd = !_obscurePwd),
                                  tooltip: _obscurePwd ? 'แสดงรหัสผ่าน' : 'ซ่อนรหัสผ่าน',
                                  icon: Icon(
                                    _obscurePwd
                                        ? Icons.visibility_off_rounded
                                        : Icons.visibility_rounded,
                                    color: Colors.white70,
                                  ),
                                ),
                              ),
                              validator: (v) =>
                                  (v == null || v.length < 6) ? 'รหัสผ่านอย่างน้อย 6 ตัว' : null,
                            ),
                            const SizedBox(height: 16),

                            // Email button
                            _socialButton(
                              bg: const Color(0xFF6D28D9),
                              fg: Colors.white,
                              icon: const Icon(Icons.login_rounded, color: Colors.white),
                              label: 'เข้าสู่ระบบ',
                              onPressed: _loadingEmail ? null : _handleEmailLogin,
                              loading: _loadingEmail,
                            ),

                            const SizedBox(height: 18),
                            _orDivider('หรือเข้าสู่ระบบด้วย'),

                            const SizedBox(height: 14),

                            // GitHub
                            _socialButton(
                              bg: Colors.black,
                              fg: Colors.white,
                              icon: Image.asset('lib/images/github_logo.png', width: 22, height: 22),
                              label: 'Continue with GitHub',
                              onPressed: _loadingGithub ? null : _handleGithubLogin,
                              loading: _loadingGithub,
                            ),
                            const SizedBox(height: 10),

                            // Facebook
                            _socialButton(
                              bg: const Color(0xFF1877F2),
                              fg: Colors.white,
                              icon: const Icon(Icons.facebook, color: Colors.white),
                              label: 'Continue with Facebook',
                              onPressed: _loadingFacebook ? null : _handleFacebookLogin,
                              loading: _loadingFacebook,
                            ),
                            const SizedBox(height: 10),

                            // Guest
                            _socialButton(
                              bg: Colors.white.withOpacity(0.08),
                              fg: Colors.white,
                              icon: const Icon(Icons.person_outline, color: Colors.white),
                              label: 'Continue as Guest',
                              onPressed: _loadingGuest ? null : _handleAnonymousLogin,
                              loading: _loadingGuest,
                              border: const BorderSide(color: Colors.white24),
                            ),

                            const SizedBox(height: 10),
                            Center(
                              child: TextButton(
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const RegisterScreen()),
                                ),
                                child: const Text(
                                  'ยังไม่มีบัญชี? สมัครสมาชิก',
                                  style: TextStyle(color: Colors.white70),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _input(String label, IconData icon) {
    return InputDecoration(
      prefixIcon: Icon(icon, color: Colors.white70),
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white70),
      filled: true,
      fillColor: Colors.white.withOpacity(0.12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    );
  }
}
