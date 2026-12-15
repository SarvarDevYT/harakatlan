import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../game/game_state.dart';
import '../services/notification_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/region_selector_sheet.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _name = TextEditingController();
  final _password = TextEditingController();
  final _invite = TextEditingController();
  final _focusNode = FocusNode();
  bool _isLogin = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _name.dispose();
    _password.dispose();
    _invite.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onContinue() {
    final name = _name.text.trim();
    final password = _password.text.trim();
    if (name.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ismingizni yozing (kamida 2 harf)')),
      );
      return;
    }
    if (password.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Parol kamida 4 ta belgidan iborat bo'lishi kerak")),
      );
      return;
    }
    if (_isLogin) {
      runWithSpinner(context, () => context.read<GameState>().login(name, password));
      return;
    }
    _showPermissionsSheet(name, password);
  }

  void _showPermissionsSheet(String name, String password) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _PermissionsBottomSheet(name: name, password: password, referralCode: _invite.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final isKeyboard = bottomInset > 50;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(children: [
        const ContourBackground(),

        // Hero castle image - slides up and dims to subtle background when keyboard is active
        AnimatedPositioned(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          top: isKeyboard ? -size.height * 0.12 : size.height * 0.08,
          left: 0,
          right: 0,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 250),
            opacity: isKeyboard ? 0.14 : 1.0,
            child: Bob(
              ms: 2600,
              child: ShaderMask(
                shaderCallback: (r) => const RadialGradient(
                  colors: [Colors.black, Colors.transparent],
                  stops: [0.6, 0.75],
                ).createShader(r),
                blendMode: BlendMode.dstIn,
                child: Image.asset('assets/images/hero.jpg', height: size.width * 1.02, fit: BoxFit.cover),
              ),
            ),
          ),
        ),

        // Yellow ribbons - completely hidden when keyboard is open so they NEVER block the input field!
        AnimatedPositioned(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          top: isKeyboard ? -120 : size.height * 0.46,
          left: -60,
          right: -60,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: isKeyboard ? 0.0 : 1.0,
            child: const SizedBox(
              height: 60,
              child: Stack(alignment: Alignment.center, children: [
                Ribbon(text: 'HAR QADAM HISOBLANADI', angle: 0.09, color: QC.text),
                Ribbon(text: 'YUR / QUR / BOSIB OL', angle: -0.1),
              ]),
            ),
          ),
        ),

        SafeArea(
          child: LayoutBuilder(
            builder: (context, c) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: c.maxHeight - 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset('assets/images/logo.png', width: 34, height: 34, fit: BoxFit.cover),
                      ),
                      const SizedBox(width: 10),
                      Text("HARAKATLAN", style: display(18, letterSpacing: 1.2)),
                    ]),

                    // Dynamic spacer: smoothly collapses when typing so the input is never pushed off-screen
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOutCubic,
                      height: isKeyboard ? 16 : size.height * 0.40,
                    ),

                    AnimatedCrossFade(
                      duration: const Duration(milliseconds: 200),
                      crossFadeState: isKeyboard ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                      firstChild: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Align(
                            alignment: Alignment.centerRight,
                            child: HandNote("kechqurun qal'ang tayyor!", size: 26),
                          ),
                          Text('YUR.', style: display(76, height: 0.9, letterSpacing: -3)),
                          Text('QUR.',
                              style: display(76, height: 0.9, letterSpacing: -3).copyWith(
                                foreground: Paint()
                                  ..style = PaintingStyle.stroke
                                  ..strokeWidth = 2
                                  ..color = QC.lime,
                              )),
                          Text('BOSIB OL.', style: display(56, color: QC.lime, height: 0.95, letterSpacing: -2)),
                        ],
                      ),
                      secondChild: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 8),
                          Text("QAL'ANGIZNI TIKLANG", style: display(26, color: QC.lime, letterSpacing: -0.5)),
                          const SizedBox(height: 4),
                          Text("O'yindagi ismingizni kiriting:", style: body(15, color: QC.muted)),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Ro'yxatdan o'tish / Kirish tanlovi
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: QC.surface2,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: QC.glassBorder),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _isLogin = false),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: !_isLogin ? QC.lime : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  "Ro'yxatdan o'tish",
                                  textAlign: TextAlign.center,
                                  style: body(13, weight: FontWeight.w700, color: !_isLogin ? QC.bg : QC.textSoft),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _isLogin = true),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: _isLogin ? QC.lime : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  "Kirish",
                                  textAlign: TextAlign.center,
                                  style: body(13, weight: FontWeight.w700, color: _isLogin ? QC.bg : QC.textSoft),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Clean, focused input field with persistent FocusNode
                    TextField(
                      controller: _name,
                      focusNode: _focusNode,
                      textInputAction: TextInputAction.next,
                      style: body(17),
                      decoration: InputDecoration(
                        labelText: 'Login (Ismingiz)',
                        hintText: 'Masalan, Jasur',
                        prefixIcon: const Icon(Icons.person_outline_rounded, color: QC.lime),
                        filled: true,
                        fillColor: QC.surface2,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: const BorderSide(color: QC.glassBorder),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: const BorderSide(color: QC.lime, width: 2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _password,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.go,
                      onSubmitted: (_) => _onContinue(),
                      style: body(17),
                      decoration: InputDecoration(
                        labelText: 'Parol',
                        hintText: 'Kamida 4 ta belgi',
                        prefixIcon: const Icon(Icons.lock_outline_rounded, color: QC.lime),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                            color: QC.muted,
                          ),
                          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                        ),
                        filled: true,
                        fillColor: QC.surface2,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: const BorderSide(color: QC.glassBorder),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: const BorderSide(color: QC.lime, width: 2),
                        ),
                      ),
                    ),
                    if (!_isLogin) ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: _invite,
                        textCapitalization: TextCapitalization.characters,
                        textInputAction: TextInputAction.go,
                        onSubmitted: (_) => _onContinue(),
                        maxLength: 6,
                        style: body(17),
                        decoration: InputDecoration(
                          counterText: '',
                          labelText: 'Taklif kodi (ixtiyoriy)',
                          hintText: "Do'stingiz kodi: ikkalangizga 2 bomba",
                          prefixIcon: const Icon(Icons.card_giftcard_rounded, color: QC.lime),
                          filled: true,
                          fillColor: QC.surface2,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: const BorderSide(color: QC.glassBorder),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: const BorderSide(color: QC.lime, width: 2),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    LimeButton(
                      label: _isLogin ? "Akkauntga kirish" : "Davom etish",
                      onPressed: _onContinue,
                      glow: true,
                    ),
                    if (isKeyboard) const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

class _PermissionsBottomSheet extends StatefulWidget {
  const _PermissionsBottomSheet({required this.name, required this.password, this.referralCode = ''});

  final String name;
  final String password;
  final String referralCode;

  @override
  State<_PermissionsBottomSheet> createState() => _PermissionsBottomSheetState();
}

class _PermissionsBottomSheetState extends State<_PermissionsBottomSheet> {
  bool _loading = false;
  String _status = '';

  Future<void> _grantAllAndStart() async {
    setState(() {
      _loading = true;
      _status = 'Joylashuv va hudud aniqlanmoqda...';
    });

    final g = context.read<GameState>();

    // 1. GPS Location va Region auto-detection
    try {
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }

      if (perm == LocationPermission.whileInUse || perm == LocationPermission.always) {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
            timeLimit: Duration(seconds: 7),
          ),
        );
        final closest = findClosestRegion(pos.latitude, pos.longitude);
        await g.changeLeague(closest.name);
      }
    } catch (_) {}

    // 2. Qadamlar va Harakat (Activity Recognition / Google Fit / Samsung Health)
    if (mounted) {
      setState(() => _status = 'Harakat sensori ruxsatlari sozlanmoqda...');
    }
    try {
      await Permission.activityRecognition.request();
    } catch (_) {}

    // 3. Push bildirishnomalar
    if (mounted) {
      setState(() => _status = 'Bildirishnomalar sozlanmoqda...');
    }
    try {
      await NotificationService.requestPermission();
    } catch (_) {}

    // 4. Ro'yxatdan o'tishni yakunlash
    if (mounted) {
      Navigator.of(context).pop();
      await runWithSpinner(context, () => g.register(widget.name, password: widget.password, referralCode: widget.referralCode));
    }
  }

  Future<void> _skipAndStart() async {
    Navigator.of(context).pop();
    await runWithSpinner(
      context,
      () => context.read<GameState>().register(widget.name, password: widget.password, referralCode: widget.referralCode),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: QC.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        border: Border(top: BorderSide(color: QC.glassBorder, width: 1.5)),
      ),
      padding: EdgeInsets.fromLTRB(22, 14, 22, 24 + MediaQuery.paddingOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(color: QC.outline, borderRadius: BorderRadius.circular(99)),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(color: QC.lime, shape: BoxShape.circle),
                child: const Icon(Icons.shield_rounded, color: QC.bg, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Xush kelibsiz, ${widget.name}!", style: display(20)),
                    const SizedBox(height: 2),
                    Text("O'yin uchun 3 ta muhim ruxsat zarur:", style: body(13, color: QC.muted)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // 1. Joylashuv
          _PermissionItem(
            icon: Icons.location_on_rounded,
            iconColor: QC.lime,
            title: "GPS Joylashuv va Hudud",
            description: "Xaritada yurgan ko'chalaringizni chizish va o'z viloyatingiz (Surxondaryo, Toshkent...) ligasini avtomatik aniqlash uchun.",
          ),
          const SizedBox(height: 12),

          // 2. Qadamlar
          _PermissionItem(
            icon: Icons.directions_walk_rounded,
            iconColor: QC.blue,
            title: "Qadamlar va Harakat (Google Fit / Samsung)",
            description: "Telefon qulflangan holatda ham kunlik qadamlaringizni to'xtovsiz hisoblab, qal'angizni mustahkamlash uchun.",
          ),
          const SizedBox(height: 12),

          // 3. Bildirishnomalar
          _PermissionItem(
            icon: Icons.notifications_active_rounded,
            iconColor: QC.orange,
            title: "Hujum va Jang Bildirishnomalari",
            description: "Qal'angiz dushman hujumiga uchraganda yoki kunlik duel boshlanganda ogohlantirish uchun.",
          ),
          const SizedBox(height: 22),

          if (_status.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: QC.lime),
                  ),
                  const SizedBox(width: 10),
                  Text(_status, style: body(12, color: QC.lime)),
                ],
              ),
            ),

          LimeButton(
            label: _loading ? "Sozlanmoqda..." : "Barcha ruxsatlarni berish",
            icon: Icons.check_circle_rounded,
            onPressed: _loading ? null : _grantAllAndStart,
            glow: true,
          ),
          const SizedBox(height: 10),
          Center(
            child: TextButton(
              onPressed: _loading ? null : _skipAndStart,
              child: Text("Keyinroq sozlash", style: body(13, color: QC.muted)),
            ),
          ),
        ],
      ),
    );
  }
}

class _PermissionItem extends StatelessWidget {
  const _PermissionItem({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: QC.surface2.withAlpha(150),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: QC.glassBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconColor.withAlpha(35),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: display(14, weight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(description, style: body(12, color: QC.textSoft)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
