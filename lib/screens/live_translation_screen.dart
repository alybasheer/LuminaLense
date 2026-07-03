import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:LuminaLense/screens/extracts_screen.dart';
import 'package:LuminaLense/screens/history_screen.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/extract_viewmodel.dart';
import '../viewmodels/history_viewmodel.dart';
import '../viewmodels/translation_viewmodel.dart';

class MjpegStream extends StatefulWidget {
  final String streamUrl;
  const MjpegStream({super.key, required this.streamUrl});
  @override
  State<MjpegStream> createState() => _MjpegStreamState();
}

class _MjpegStreamState extends State<MjpegStream> {
  Uint8List? _imageBytes;
  bool _isLoading = true;
  bool _isFetching = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startFetching();
  }

  void _startFetching() {
    _timer = Timer.periodic(
        const Duration(milliseconds: 1000), (_) => _fetchFrame());
  }

  Future<void> _fetchFrame() async {
    if (_isFetching) return;
    _isFetching = true;
    try {
      final response = await http
          .get(Uri.parse(
              "http://192.168.1.50/capture?t=${DateTime.now().millisecondsSinceEpoch}"))
          .timeout(const Duration(seconds: 3));
      if (response.statusCode == 200 && mounted) {
        setState(() {
          _imageBytes = response.bodyBytes;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    } finally {
      _isFetching = false;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SizedBox(
          height: 220,
          child: Center(
              child: CircularProgressIndicator(color: Color(0xFF4f8ef7))));
    }
    if (_imageBytes == null) {
      return SizedBox(
          height: 220,
          child: Center(
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.08),
                        shape: BoxShape.circle),
                    child: const Icon(Icons.videocam_off_rounded,
                        size: 28, color: Colors.red)),
                const SizedBox(height: 10),
                const Text('Camera not available',
                    style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w600,
                        fontSize: 13)),
                const SizedBox(height: 4),
                Text('Make sure ESP32 is on',
                    style: TextStyle(
                        color: Colors.grey.shade400, fontSize: 11)),
              ])));
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
          height: 220,
          width: double.infinity,
          child: Image.memory(_imageBytes!, fit: BoxFit.cover)),
    );
  }
}

class LiveTranslationScreen extends StatefulWidget {
  const LiveTranslationScreen({super.key});
  @override
  State<LiveTranslationScreen> createState() => _LiveTranslationScreenState();
}

class _LiveTranslationScreenState extends State<LiveTranslationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // ── Font size loaded from SharedPreferences ─────────────────────────────
  double _fontSize = 16.0;
  static const String _fontSizeKey = 'extracted_text_font_size';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadFontSize();
  }

  Future<void> _loadFontSize() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _fontSize = prefs.getDouble(_fontSizeKey) ?? 16.0;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _saveToHistory(
      BuildContext context, TranslationViewModel vm) async {
    final authVm = Provider.of<AuthViewModel>(context, listen: false);
    final historyVm = Provider.of<HistoryViewModel>(context, listen: false);
    if (authVm.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please login first')));
      return;
    }
    final success = await historyVm.addToHistory(
        userId: authVm.currentUser!.id,
        action: 'translation',
        data: {
          'original_text': vm.capturedText,
          'translated_text': vm.translatedText,
          'language': vm.selectedLanguage,
          'timestamp': DateTime.now().toIso8601String()
        });
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(success ? 'Saved to history' : 'Failed to save'),
          backgroundColor: success ? Colors.green : Colors.red));
    }
  }

  Future<void> _saveAsExtract(
      BuildContext context, TranslationViewModel vm) async {
    final authVm = Provider.of<AuthViewModel>(context, listen: false);
    final extractVm = Provider.of<ExtractViewModel>(context, listen: false);
    if (authVm.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please login first')));
      return;
    }
    if (vm.capturedText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No text to save')));
      return;
    }
    showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              title: const Text('Save Extract',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              content: const TextField(
                  decoration: InputDecoration(
                      hintText: 'Enter a title',
                      border: OutlineInputBorder())),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Cancel')),
                TextButton(
                    onPressed: () async {
                      Navigator.pop(ctx);
                      final success = await extractVm.createExtract(
                          userId: authVm.currentUser!.id,
                          title: 'Extract ${DateTime.now()}',
                          content: {
                            'original_text': vm.capturedText,
                            'translated_text': vm.translatedText,
                            'language': vm.selectedLanguage,
                            'status': 'active'
                          });
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(success
                                ? 'Extract saved'
                                : 'Failed to save extract'),
                            backgroundColor:
                                success ? Colors.green : Colors.red));
                      }
                    },
                    child: const Text('Save')),
              ],
            ));
  }

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<TranslationViewModel>(context);
    return Scaffold(
      backgroundColor: const Color(0xFF0f0f1a),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0f0f1a),
        elevation: 0,
        title: RichText(
            text: const TextSpan(children: [
          TextSpan(
              text: 'Trans',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.white)),
          TextSpan(
              text: 'Vision',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF4f8ef7))),
        ])),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFF4f8ef7),
          indicatorSize: TabBarIndicatorSize.label,
          labelColor: const Color(0xFF4f8ef7),
          unselectedLabelColor: Colors.white38,
          tabs: const [
            Tab(icon: Icon(Icons.translate_rounded), text: 'Translate'),
            Tab(icon: Icon(Icons.history_rounded), text: 'History'),
            Tab(icon: Icon(Icons.image_search_rounded), text: 'Extracts'),
          ],
        ),
      ),
      body: TabBarView(controller: _tabController, children: [
        _buildTranslationTab(context, vm),
        const HistoryScreen(),
        const ExtractsScreen(),
      ]),
    );
  }

  Widget _buildTranslationTab(BuildContext context, TranslationViewModel vm) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        // ── Language selector (15 languages) ────────────────────────────────
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(14),
              border:
                  Border.all(color: Colors.white.withOpacity(0.1))),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: vm.selectedLanguage,
              dropdownColor: const Color(0xFF1a1a2e),
              style: const TextStyle(color: Colors.white, fontSize: 14),
              icon: const Icon(Icons.keyboard_arrow_down_rounded,
                  color: Color(0xFF4f8ef7)),
              items: const [
                // Original 5
                DropdownMenuItem(value: 'en', child: Text('English')),
                DropdownMenuItem(value: 'ur', child: Text('Urdu')),
                DropdownMenuItem(value: 'de', child: Text('German')),
                DropdownMenuItem(value: 'es', child: Text('Spanish')),
                DropdownMenuItem(value: 'fr', child: Text('French')),
                // 10 new languages
                DropdownMenuItem(value: 'ar', child: Text('Arabic')),
                DropdownMenuItem(
                    value: 'zh', child: Text('Chinese (Simplified)')),
                DropdownMenuItem(value: 'hi', child: Text('Hindi')),
                DropdownMenuItem(value: 'ja', child: Text('Japanese')),
                DropdownMenuItem(value: 'ko', child: Text('Korean')),
                DropdownMenuItem(value: 'pt', child: Text('Portuguese')),
                DropdownMenuItem(value: 'ru', child: Text('Russian')),
                DropdownMenuItem(value: 'tr', child: Text('Turkish')),
                DropdownMenuItem(value: 'it', child: Text('Italian')),
                DropdownMenuItem(value: 'nl', child: Text('Dutch')),
              ],
              onChanged: (val) {
                if (val != null) vm.changeLanguage(val);
              },
            ),
          ),
        ),

        const SizedBox(height: 14),

        // ── Camera preview ───────────────────────────────────────────────────
        Container(
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: const Color(0xFF4f8ef7).withOpacity(0.3)),
          ),
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 10),
              child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Live Camera',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                    Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20)),
                        child: Row(children: [
                          Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle)),
                          const SizedBox(width: 5),
                          const Text('LIVE',
                              style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1)),
                        ])),
                  ]),
            ),
            const Padding(
                padding: EdgeInsets.fromLTRB(10, 0, 10, 10),
                child: MjpegStream(
                    streamUrl: 'http://192.168.1.50/capture')),
          ]),
        ),

        const SizedBox(height: 14),

        // ── Action buttons row: ESP32 capture + Demo mode ─────────────────
        Row(children: [
          // ESP32 Capture button
          Expanded(
            flex: 3,
            child: SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: vm.isProcessing
                    ? null
                    : () => vm.captureAndTranslate(demoMode: false),
                icon: const Icon(Icons.camera_alt_rounded),
                label: const Text('Capture & Translate',
                    style: TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4f8ef7),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Demo Mode button (uses mobile camera)
          Expanded(
            flex: 2,
            child: SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: vm.isProcessing
                    ? null
                    : () => vm.captureAndTranslate(demoMode: true),
                icon: const Icon(Icons.phone_android_rounded, size: 18),
                label: const Text('Demo',
                    style: TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7c5cbf),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ),
        ]),

        const SizedBox(height: 14),

        // ── Results area ─────────────────────────────────────────────────────
        if (vm.isProcessing)
          const Center(
              child: Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(
                      color: Color(0xFF4f8ef7))))
        else if (vm.error != null)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.08),
              borderRadius: BorderRadius.circular(16),
              border:
                  Border.all(color: Colors.red.withOpacity(0.3)),
            ),
            child: Row(children: [
              const Icon(Icons.error_outline_rounded,
                  color: Colors.red, size: 18),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(vm.error!,
                      style: const TextStyle(
                          color: Colors.red, fontSize: 13))),
            ]),
          )
        else if (vm.translatedText.isNotEmpty ||
            vm.capturedText.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: const Color(0xFF4f8ef7).withOpacity(0.3)),
            ),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Icon(Icons.translate_rounded,
                        color: Color(0xFF4f8ef7), size: 16),
                    const SizedBox(width: 6),
                    const Text('Translation Result',
                        style: TextStyle(
                            color: Color(0xFF4f8ef7),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5)),
                  ]),
                  const SizedBox(height: 10),
                  // Font size applied from saved preferences
                  Text(
                    vm.translatedText.isNotEmpty
                        ? vm.translatedText
                        : vm.capturedText,
                    style: TextStyle(
                        fontSize: _fontSize,
                        color: Colors.white,
                        height: 1.5),
                  ),
                ]),
          )
        else
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(14)),
            child: Center(
                child: Text(
                    'Point camera at text and tap Capture\nor use Demo to use your phone camera',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: Colors.white38, fontSize: 13))),
          ),

        const SizedBox(height: 12),

        if (vm.translatedText.isNotEmpty) ...[
          SizedBox(
            height: 46,
            child: ElevatedButton.icon(
              onPressed: vm.speak,
              icon: const Icon(Icons.volume_up_rounded, size: 18),
              label: const Text('Speak',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7c5cbf),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
                child: OutlinedButton(
              onPressed: () => _saveToHistory(context, vm),
              style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF4f8ef7),
                  side: const BorderSide(color: Color(0xFF4f8ef7)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 12)),
              child: const Text('Save History',
                  style: TextStyle(fontWeight: FontWeight.w600)),
            )),
            const SizedBox(width: 10),
            Expanded(
                child: OutlinedButton(
              onPressed: () => _saveAsExtract(context, vm),
              style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF7c5cbf),
                  side: const BorderSide(color: Color(0xFF7c5cbf)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 12)),
              child: const Text('Save Extract',
                  style: TextStyle(fontWeight: FontWeight.w600)),
            )),
          ]),
        ],
        const SizedBox(height: 20),
      ]),
    );
  }
}
