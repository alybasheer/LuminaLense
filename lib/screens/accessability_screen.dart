import 'package:flutter/material.dart';

class AccessibilityScreen extends StatefulWidget {
  const AccessibilityScreen({super.key});
  @override
  State<AccessibilityScreen> createState() => _AccessibilityScreenState();
}

class _AccessibilityScreenState extends State<AccessibilityScreen> {
  bool voiceFeedback = true;
  bool highContrast = false;
  bool largeText = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FF),
      appBar: AppBar(
        title: const Text('Accessibility', style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1a1a2e))),
        backgroundColor: Colors.transparent, elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1a1a2e)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Accessibility', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF4f8ef7), letterSpacing: 0.5)),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.withOpacity(0.08))),
            child: Column(children: [
              _switchTile('Voice Feedback', 'Read translations aloud automatically', Icons.record_voice_over_rounded, voiceFeedback, (v) => setState(() => voiceFeedback = v)),
              Divider(height: 1, indent: 56, color: Colors.grey.withOpacity(0.1)),
              _switchTile('High Contrast Mode', 'Improve text visibility', Icons.contrast_rounded, highContrast, (v) => setState(() => highContrast = v)),
              Divider(height: 1, indent: 56, color: Colors.grey.withOpacity(0.1)),
              _switchTile('Large Text', 'Increase text size throughout the app', Icons.text_fields_rounded, largeText, (v) => setState(() => largeText = v)),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _switchTile(String title, String subtitle, IconData icon, bool value, ValueChanged<bool> onChanged) => SwitchListTile(
    value: value, onChanged: onChanged,
    secondary: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: const Color(0xFF4f8ef7).withOpacity(0.08), borderRadius: BorderRadius.circular(10)),
      child: Icon(icon, color: const Color(0xFF4f8ef7), size: 20)),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFF1a1a2e))),
    subtitle: Text(subtitle, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
    activeColor: const Color(0xFF4f8ef7),
  );
}
