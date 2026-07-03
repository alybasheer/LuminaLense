import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:LuminaLense/viewmodels/auth_viewmodel.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool autoTranslate = true;
  String selectedLanguage = 'en';
  bool soundEnabled = true;
  bool hapticEnabled = true;

  // ── Font Size ──────────────────────────────────────────────────────────────
  double _fontSize = 16.0;
  static const String _fontSizeKey = 'extracted_text_font_size';
  static const double _minFontSize = 12.0;
  static const double _maxFontSize = 32.0;

  @override
  void initState() {
    super.initState();
    _loadFontSize();
  }

  Future<void> _loadFontSize() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _fontSize = prefs.getDouble(_fontSizeKey) ?? 16.0;
    });
  }

  Future<void> _saveFontSize(double size) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_fontSizeKey, size);
  }

  // ── Haptic helper ──────────────────────────────────────────────────────────
  void _haptic() {
    if (hapticEnabled) HapticFeedback.lightImpact();
  }

  // ── Snackbar helper ────────────────────────────────────────────────────────
  void _snack(String msg, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: error ? Colors.red.shade600 : const Color(0xFF4f8ef7),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FF),
      appBar: AppBar(
        title: const Text('Settings',
            style: TextStyle(
                fontWeight: FontWeight.w700, color: Color(0xFF1a1a2e))),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1a1a2e)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // ── Translation ────────────────────────────────────────────────────
          _sectionTitle('Translation'),
          _settingsCard(children: [
            _switchTile(
              'Auto Translate',
              'Automatically translate captured text',
              Icons.translate_rounded,
              autoTranslate,
              (v) {
                _haptic();
                setState(() => autoTranslate = v);
              },
            ),
            _divider(),
            _navTile(
              'Default Language',
              _langName(selectedLanguage),
              Icons.language_rounded,
              () => _showLanguageDialog(),
            ),
          ]),

          const SizedBox(height: 20),

          // ── Text Display ───────────────────────────────────────────────────
          _sectionTitle('Text Display'),
          _settingsCard(children: [_fontSizeTile()]),

          const SizedBox(height: 20),

          // ── Audio & Haptics ────────────────────────────────────────────────
          _sectionTitle('Audio & Haptics'),
          _settingsCard(children: [
            _switchTile(
              'Sound',
              'Enable audio feedback',
              Icons.volume_up_rounded,
              soundEnabled,
              (v) {
                _haptic();
                setState(() => soundEnabled = v);
              },
            ),
            _divider(),
            _switchTile(
              'Haptic Feedback',
              'Enable vibration on interactions',
              Icons.vibration_rounded,
              hapticEnabled,
              (v) {
                if (v) HapticFeedback.lightImpact();
                setState(() => hapticEnabled = v);
              },
            ),
          ]),

          const SizedBox(height: 20),

          // ── Device ────────────────────────────────────────────────────────
          _sectionTitle('Device'),
          _settingsCard(children: [
            _navTile(
              'Connected Device',
              'ESP32-CAM',
              Icons.sensors_rounded,
              () {
                _haptic();
                Navigator.pushNamed(context, '/pair');
              },
            ),
          ]),

          const SizedBox(height: 20),

          // ── Account ───────────────────────────────────────────────────────
          _sectionTitle('Account'),
          _settingsCard(children: [
            _navTile(
              'Change Password',
              'Update your account password',
              Icons.lock_outline_rounded,
              () {
                _haptic();
                _showChangePasswordDialog();
              },
            ),
            _divider(),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.logout_rounded,
                    color: Colors.red, size: 20),
              ),
              title: const Text('Sign Out',
                  style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                      fontSize: 14)),
              trailing: const Icon(Icons.chevron_right_rounded,
                  color: Colors.red, size: 18),
              onTap: () {
                _haptic();
                _showSignOutDialog();
              },
            ),
          ]),

          const SizedBox(height: 20),

          // ── About ─────────────────────────────────────────────────────────
          _sectionTitle('About'),
          _settingsCard(children: [
            _navTile(
              'App Version',
              '1.0.0',
              Icons.info_outline_rounded,
              () {
                _haptic();
                _showAboutDialog();
              },
            ),
            _divider(),
            _navTile(
              'Privacy Policy',
              'How we handle your data',
              Icons.policy_outlined,
              () {
                _haptic();
                _launchUrl(
                    'https://www.termsfeed.com/live/privacy-policy-template');
              },
            ),
            _divider(),
            _navTile(
              'Terms & Conditions',
              'Terms of use',
              Icons.description_outlined,
              () {
                _haptic();
                _launchUrl(
                    'https://www.termsfeed.com/live/terms-conditions-template');
              },
            ),
          ]),

          const SizedBox(height: 32),
        ]),
      ),
    );
  }

  // ── Font Size Tile ─────────────────────────────────────────────────────────
  Widget _fontSizeTile() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF4f8ef7).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.format_size_rounded,
                    color: Color(0xFF4f8ef7), size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Extracted Text Size',
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: Color(0xFF1a1a2e))),
                    Text('Adjust the font size of translated text',
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey.shade500)),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF4f8ef7).withOpacity(0.10),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${_fontSize.round()}px',
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF4f8ef7)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Live preview box
          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F4FF),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: const Color(0xFF4f8ef7).withOpacity(0.18)),
            ),
            child: Text(
              'Sample extracted text preview',
              style: TextStyle(
                fontSize: _fontSize,
                color: const Color(0xFF1a1a2e),
                height: 1.4,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 4),

          // Slider row
          Row(
            children: [
              const Icon(Icons.text_decrease_rounded,
                  size: 16, color: Color(0xFF4f8ef7)),
              Expanded(
                child: SliderTheme(
                  data: SliderThemeData(
                    trackHeight: 3,
                    thumbShape:
                        const RoundSliderThumbShape(enabledThumbRadius: 8),
                    overlayShape:
                        const RoundSliderOverlayShape(overlayRadius: 16),
                    activeTrackColor: const Color(0xFF4f8ef7),
                    inactiveTrackColor:
                        const Color(0xFF4f8ef7).withOpacity(0.18),
                    thumbColor: const Color(0xFF4f8ef7),
                    overlayColor:
                        const Color(0xFF4f8ef7).withOpacity(0.12),
                  ),
                  child: Slider(
                    min: _minFontSize,
                    max: _maxFontSize,
                    divisions: 20,
                    value: _fontSize,
                    onChanged: (v) {
                      _haptic();
                      setState(() => _fontSize = v);
                    },
                    onChangeEnd: (v) async {
                      await _saveFontSize(v);
                      _snack('Font size saved (${v.round()}px)');
                    },
                  ),
                ),
              ),
              const Icon(Icons.text_increase_rounded,
                  size: 20, color: Color(0xFF4f8ef7)),
            ],
          ),

          // Quick-pick preset buttons
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (final size in [12.0, 16.0, 20.0, 24.0, 28.0])
                GestureDetector(
                  onTap: () async {
                    _haptic();
                    setState(() => _fontSize = size);
                    await _saveFontSize(size);
                    _snack('Font size set to ${size.round()}px');
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: _fontSize.round() == size.round()
                          ? const Color(0xFF4f8ef7)
                          : const Color(0xFF4f8ef7).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${size.round()}',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _fontSize.round() == size.round()
                              ? Colors.white
                              : const Color(0xFF4f8ef7)),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Reusable widgets ───────────────────────────────────────────────────────

  Widget _sectionTitle(String title) => Padding(
        padding: const EdgeInsets.only(bottom: 10, left: 4),
        child: Text(title,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF4f8ef7),
                letterSpacing: 0.5)),
      );

  Widget _settingsCard({required List<Widget> children}) => Container(
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.withOpacity(0.08))),
        child: Column(children: children),
      );

  Widget _divider() =>
      Divider(height: 1, indent: 56, color: Colors.grey.withOpacity(0.1));

  Widget _switchTile(String title, String subtitle, IconData icon, bool value,
          ValueChanged<bool> onChanged) =>
      SwitchListTile(
        value: value,
        onChanged: onChanged,
        secondary: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: const Color(0xFF4f8ef7).withOpacity(0.08),
                borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: const Color(0xFF4f8ef7), size: 20)),
        title: Text(title,
            style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Color(0xFF1a1a2e))),
        subtitle: Text(subtitle,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
        activeColor: const Color(0xFF4f8ef7),
      );

  Widget _navTile(
          String title, String subtitle, IconData icon, VoidCallback onTap) =>
      ListTile(
        onTap: onTap,
        leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: const Color(0xFF4f8ef7).withOpacity(0.08),
                borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: const Color(0xFF4f8ef7), size: 20)),
        title: Text(title,
            style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Color(0xFF1a1a2e))),
        subtitle: subtitle.isNotEmpty
            ? Text(subtitle,
                style:
                    TextStyle(fontSize: 12, color: Colors.grey.shade500))
            : null,
        trailing: const Icon(Icons.chevron_right_rounded,
            color: Color(0xFFCCCCCC), size: 18),
      );

  // ── Language helpers ───────────────────────────────────────────────────────

  // Original 5 + 10 new languages = 15 total
  static const Map<String, String> _langs = {
    'en': 'English',
    'ur': 'Urdu',
    'de': 'German',
    'es': 'Spanish',
    'fr': 'French',
    'ar': 'Arabic',
    'zh': 'Chinese (Simplified)',
    'hi': 'Hindi',
    'ja': 'Japanese',
    'ko': 'Korean',
    'pt': 'Portuguese',
    'ru': 'Russian',
    'tr': 'Turkish',
    'it': 'Italian',
    'nl': 'Dutch',
  };

  String _langName(String code) => _langs[code] ?? 'English';

  // ── Dialogs ────────────────────────────────────────────────────────────────

  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Select Language',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final e in _langs.entries)
                  RadioListTile<String>(
                    value: e.key,
                    groupValue: selectedLanguage,
                    activeColor: const Color(0xFF4f8ef7),
                    onChanged: (v) {
                      _haptic();
                      setState(() => selectedLanguage = v!);
                      Navigator.pop(ctx);
                    },
                    title: Text(e.value),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showChangePasswordDialog() {
    final newCtrl = TextEditingController();
    final confCtrl = TextEditingController();
    bool newVisible = false;
    bool confVisible = false;
    bool isLoading = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20)),
          title: const Text('Change Password',
              style: TextStyle(fontWeight: FontWeight.w700)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: newCtrl,
                obscureText: !newVisible,
                decoration: InputDecoration(
                  labelText: 'New Password',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(newVisible
                        ? Icons.visibility_off
                        : Icons.visibility),
                    onPressed: () =>
                        setDialogState(() => newVisible = !newVisible),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: confCtrl,
                obscureText: !confVisible,
                decoration: InputDecoration(
                  labelText: 'Confirm New Password',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(confVisible
                        ? Icons.visibility_off
                        : Icons.visibility),
                    onPressed: () =>
                        setDialogState(() => confVisible = !confVisible),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: isLoading ? null : () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: isLoading
                  ? null
                  : () async {
                      final newPass = newCtrl.text.trim();
                      final confPass = confCtrl.text.trim();
                      if (newPass.isEmpty || confPass.isEmpty) {
                        _snack('Please fill in all fields.', error: true);
                        return;
                      }
                      if (newPass.length < 6) {
                        _snack('Password must be at least 6 characters.',
                            error: true);
                        return;
                      }
                      if (newPass != confPass) {
                        _snack('Passwords do not match.', error: true);
                        return;
                      }
                      setDialogState(() => isLoading = true);
                      final auth = context.read<AuthViewModel>();
                      final success =
                          await auth.changePassword(newPassword: newPass);
                      setDialogState(() => isLoading = false);
                      if (!mounted) return;
                      Navigator.pop(ctx);
                      if (success) {
                        _haptic();
                        _snack('Password updated successfully!');
                      } else {
                        _snack(auth.error ?? 'Failed to update password.',
                            error: true);
                      }
                    },
              child: isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Update',
                      style: TextStyle(color: Color(0xFF4f8ef7))),
            ),
          ],
        ),
      ),
    );
  }

  void _showSignOutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: const Text('Sign Out',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              await context.read<AuthViewModel>().signOut();
              if (mounted) {
                Navigator.pop(ctx);
                Navigator.pushReplacementNamed(context, '/login');
              }
            },
            child: const Text('Sign Out',
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF4f8ef7).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.translate_rounded,
                color: Color(0xFF4f8ef7), size: 24),
          ),
          const SizedBox(width: 12),
          const Text('TransVision',
              style: TextStyle(fontWeight: FontWeight.w700)),
        ]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _aboutRow('Version', '1.0.0'),
            _aboutRow('Platform', 'Flutter / Dart'),
            _aboutRow('Backend', 'Supabase'),
            _aboutRow('Device', 'ESP32-CAM'),
            const SizedBox(height: 10),
            Text(
              'TransVision lets you capture and translate text in real-time '
                  'using your ESP32-CAM smart glasses.',
              style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  height: 1.5),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close',
                style: TextStyle(color: Color(0xFF4f8ef7))),
          ),
        ],
      ),
    );
  }

  Widget _aboutRow(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Text('$label: ',
                style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: Color(0xFF1a1a2e))),
            Text(value,
                style: TextStyle(
                    fontSize: 13, color: Colors.grey.shade600)),
          ],
        ),
      );

  // ── URL launcher ───────────────────────────────────────────────────────────

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      _snack('Could not open the link.', error: true);
    }
  }
}
