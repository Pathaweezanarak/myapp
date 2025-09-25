import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_screen.dart'; // <- นำเข้าหน้า Login (ปรับ path ถ้าไฟล์อยู่คนละโฟลเดอร์)

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameCtrl = TextEditingController(text: 'Guest');
  bool _autoPlay = true;
  bool _notify = true;
  bool _dataSaver = false;
  String _theme = 'system';
  String _locale = 'th';

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final p = await SharedPreferences.getInstance();
    _nameCtrl.text = p.getString('profile_name') ?? 'Guest';
    _autoPlay = p.getBool('pref_autoplay') ?? true;
    _notify = p.getBool('pref_notify') ?? true;
    _dataSaver = p.getBool('pref_datasaver') ?? false;
    _theme = p.getString('app_theme') ?? 'system';
    _locale = p.getString('app_locale') ?? 'th';
    if (mounted) setState(() {});
  }

  Future<void> _savePrefs() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('profile_name', _nameCtrl.text.trim());
    await p.setBool('pref_autoplay', _autoPlay);
    await p.setBool('pref_notify', _notify);
    await p.setBool('pref_datasaver', _dataSaver);
    await p.setString('app_theme', _theme);
    await p.setString('app_locale', _locale);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('บันทึกการตั้งค่าแล้ว')),
    );
  }

  Future<void> _clearPrefs() async {
    final p = await SharedPreferences.getInstance();
    await p.remove('profile_name');
    await p.remove('pref_autoplay');
    await p.remove('pref_notify');
    await p.remove('pref_datasaver');
    await p.remove('app_theme');
    await p.remove('app_locale');
    await _loadPrefs();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('ล้างข้อมูลหน้านี้แล้ว')),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final accent = const Color(0xFF8B5CF6);

    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 240,
                backgroundColor: c.surface,
                elevation: 0,
                // -------------------- ปุ่ม Logout ขวาบน (เพิ่มใหม่) --------------------
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(25),
                      onTap: () async {
                        // ถ้ามีตัวแปรสถานะ login ให้ลบก่อน (ไม่มีไม่เป็นไร)
                        final p = await SharedPreferences.getInstance();
                        await p.remove('auth_token');
                        await p.remove('is_logged_in');

                        if (!mounted) return;
                        // กลับไปหน้า Login และไม่ให้ย้อนกลับกลับมาหน้านี้
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const LoginScreen()),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('ออกจากระบบแล้ว')),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.purpleAccent.withOpacity(0.4),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.logout, color: Colors.white, size: 18),
                            SizedBox(width: 6),
                            Text(
                              "Logout",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
                // ------------------------------------------------------------------------
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFF0F1020), Color(0xFF1C1E28)],
                          ),
                        ),
                      ),
                      Positioned(
                        top: -40,
                        right: -30,
                        child: Container(
                          width: 180,
                          height: 180,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: accent.withOpacity(.2),
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 18),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    colors: [accent, accent.withOpacity(.4)],
                                  ),
                                ),
                                child: const CircleAvatar(
                                  radius: 38,
                                  backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=12'),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                _nameCtrl.text,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 10),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.08),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: Colors.white.withOpacity(0.12)),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        _MiniStat(label: 'โพสต์', value: '12'),
                                        SizedBox(width: 12),
                                        _MiniStat(label: 'ที่ถูกใจ', value: '48'),
                                        SizedBox(width: 12),
                                        _MiniStat(label: 'ติดตาม', value: '5'),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SectionCard(
                        title: 'โปรไฟล์',
                        child: Column(
                          children: [
                            TextField(
                              controller: _nameCtrl,
                              decoration: const InputDecoration(
                                labelText: 'ชื่อที่แสดง',
                                prefixIcon: Icon(Icons.person_outline),
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: _OutlinedPill(
                                    icon: Icons.share_outlined,
                                    label: 'แชร์โปรไฟล์',
                                    onTap: () {},
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _OutlinedPill(
                                    icon: Icons.edit_outlined,
                                    label: 'แก้ไขข้อมูล',
                                    onTap: () {},
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      _SectionCard(
                        title: 'การเล่นสื่อ',
                        child: Column(
                          children: [
                            SwitchListTile(
                              title: const Text('เล่นวิดีโออัตโนมัติ'),
                              value: _autoPlay,
                              onChanged: (v) => setState(() => _autoPlay = v),
                            ),
                            const Divider(height: 0),
                            SwitchListTile(
                              title: const Text('โหมดประหยัดดาต้า'),
                              subtitle: const Text('ลดความละเอียดเมื่อใช้เครือข่ายมือถือ'),
                              value: _dataSaver,
                              onChanged: (v) => setState(() => _dataSaver = v),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      _SectionCard(
                        title: 'การแจ้งเตือน',
                        child: SwitchListTile(
                          title: const Text('รับการแจ้งเตือน'),
                          value: _notify,
                          onChanged: (v) => setState(() => _notify = v),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _SectionCard(
                        title: 'รูปลักษณ์ & ภาษา',
                        child: Column(
                          children: [
                            _DropdownTile(
                              icon: Icons.color_lens_outlined,
                              title: 'ธีมแอพ',
                              value: _theme,
                              items: const [
                                DropdownMenuItem(value: 'system', child: Text('ตามระบบ')),
                                DropdownMenuItem(value: 'light', child: Text('สว่าง')),
                                DropdownMenuItem(value: 'dark', child: Text('มืด')),
                              ],
                              onChanged: (v) => setState(() => _theme = v ?? 'system'),
                            ),
                            const Divider(height: 0),
                            _DropdownTile(
                              icon: Icons.language_outlined,
                              title: 'ภาษา',
                              value: _locale,
                              items: const [
                                DropdownMenuItem(value: 'th', child: Text('ไทย')),
                                DropdownMenuItem(value: 'en', child: Text('English')),
                              ],
                              onChanged: (v) => setState(() => _locale = v ?? 'th'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      _SectionCard(
                        title: 'ทั่วไป',
                        child: Column(
                          children: const [
                            ListTile(
                              leading: Icon(Icons.info_outline),
                              title: Text('เกี่ยวกับแอพ'),
                              subtitle: Text('เวอร์ชัน 1.0.0'),
                            ),
                            Divider(height: 0),
                            ListTile(
                              leading: Icon(Icons.feedback_outlined),
                              title: Text('ส่งฟีดแบ็ก'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: SafeArea(
              child: Material(
                elevation: 12,
                borderRadius: BorderRadius.circular(16),
                color: const Color(0xFF1C1E28),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _savePrefs,
                          icon: const Icon(Icons.save_outlined),
                          label: const Text('บันทึก'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton.icon(
                        onPressed: _clearPrefs,
                        icon: const Icon(Icons.restore_outlined),
                        label: const Text('ล้างข้อมูลหน้านี้'),
                      ),
                    ],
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

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  const _MiniStat({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          value,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
        ),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(color: Colors.white.withOpacity(.85))),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _SectionCard({required this.title, required this.child});
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8, left: 6),
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        Material(
          elevation: 2,
          color: c.surface,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: child,
          ),
        ),
      ],
    );
  }
}

class _DropdownTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final List<DropdownMenuItem<String>> items;
  final ValueChanged<String?> onChanged;

  const _DropdownTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: DropdownButton<String>(value: value, items: items, onChanged: onChanged),
      contentPadding: const EdgeInsets.symmetric(horizontal: 6),
    );
  }
}

class _OutlinedPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _OutlinedPill({required this.icon, required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: c.outlineVariant),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
