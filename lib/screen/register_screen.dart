import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  late VideoPlayerController _vc;
  bool _inited = false;
  bool _loading = false;

  // 👇 เพิ่มตัวแปรควบคุมโชว์/ซ่อนรหัสผ่าน
  bool _obscurePwd = true;
  bool _obscureConfirm = true;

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
    _confirm.dispose();
    _vc.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_form.currentState!.validate()) return;
    if (_password.text != _confirm.text) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('รหัสผ่านไม่ตรงกัน')),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      await AuthService.register(
        email: _email.text.trim(),
        password: _password.text,
      );
      if (!mounted) return;
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_friendlyError(e))),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('สมัครไม่สำเร็จ: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _friendlyError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'อีเมลนี้ถูกใช้แล้ว';
      case 'invalid-email':
        return 'อีเมลไม่ถูกต้อง';
      case 'weak-password':
        return 'รหัสผ่านอ่อนเกินไป (อย่างน้อย 6 ตัว)';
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
          Container(color: Colors.black.withOpacity(0.55)),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'สมัครสมาชิก',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Email
                        TextFormField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: 'อีเมล',
                            labelStyle: const TextStyle(color: Colors.white70),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.12),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          validator: (v) =>
                              (v == null || !v.contains('@')) ? 'กรอกอีเมลให้ถูกต้อง' : null,
                        ),
                        const SizedBox(height: 14),

                        // Password + 👁️ ปุ่มลูกตา
                        TextFormField(
                          controller: _password,
                          obscureText: _obscurePwd,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: 'รหัสผ่าน',
                            labelStyle: const TextStyle(color: Colors.white70),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.12),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                            suffixIcon: IconButton(
                              onPressed: () =>
                                  setState(() => _obscurePwd = !_obscurePwd),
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
                        const SizedBox(height: 14),

                        // Confirm password + 👁️ ปุ่มลูกตา
                        TextFormField(
                          controller: _confirm,
                          obscureText: _obscureConfirm,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: 'ยืนยันรหัสผ่าน',
                            labelStyle: const TextStyle(color: Colors.white70),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.12),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                            suffixIcon: IconButton(
                              onPressed: () => setState(
                                  () => _obscureConfirm = !_obscureConfirm),
                              tooltip:
                                  _obscureConfirm ? 'แสดงรหัสผ่าน' : 'ซ่อนรหัสผ่าน',
                              icon: Icon(
                                _obscureConfirm
                                    ? Icons.visibility_off_rounded
                                    : Icons.visibility_rounded,
                                color: Colors.white70,
                              ),
                            ),
                          ),
                          validator: (v) =>
                              (v == null || v.length < 6) ? 'รหัสผ่านอย่างน้อย 6 ตัว' : null,
                        ),
                        const SizedBox(height: 22),

                        SizedBox(
                          height: 54,
                          child: ElevatedButton(
                            onPressed: _loading ? null : _handleRegister,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF6D28D9),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: _loading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'สมัครสมาชิก',
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        TextButton(
                          onPressed: _loading ? null : () => Navigator.pop(context),
                          child: const Text(
                            'กลับไปหน้าล็อกอิน',
                            style: TextStyle(color: Colors.white70),
                          ),
                        ),
                      ],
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
}
