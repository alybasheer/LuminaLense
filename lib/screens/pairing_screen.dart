import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/ble_viewmodel.dart';
import 'live_translation_screen.dart';

class PairingScreen extends StatelessWidget {
  const PairingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bleVM = Provider.of<BleViewModel>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FF),
      appBar: AppBar(
        title: const Text('Device Setup', style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1a1a2e))),
        backgroundColor: Colors.transparent, elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1a1a2e)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Device illustration
            Container(
              width: 120, height: 120,
              decoration: BoxDecoration(
                color: const Color(0xFF4f8ef7).withOpacity(0.08),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF4f8ef7).withOpacity(0.3), width: 2, style: BorderStyle.solid),
              ),
              child: const Icon(Icons.sensors_rounded, size: 52, color: Color(0xFF4f8ef7)),
            ),
            const SizedBox(height: 20),
            const Text('Connect ESP32-CAM', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF1a1a2e))),
            const SizedBox(height: 8),
            Text('Make sure your device is powered on\nand on the same WiFi network',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade500, height: 1.5)),
            const SizedBox(height: 28),
            // IP info card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.withOpacity(0.1)),
              ),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: const Color(0xFF4f8ef7).withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.wifi_rounded, color: Color(0xFF4f8ef7), size: 22),
                ),
                const SizedBox(width: 14),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Device IP Address', style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                  const Text('192.168.1.50', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF4f8ef7))),
                ]),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                  child: Row(children: [
                    Container(width: 6, height: 6, decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle)),
                    const SizedBox(width: 5),
                    const Text('Ready', style: TextStyle(fontSize: 11, color: Colors.green, fontWeight: FontWeight.w600)),
                  ]),
                ),
              ]),
            ),
            const SizedBox(height: 16),
            // Demo mode toggle
            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.grey.withOpacity(0.1))),
              child: SwitchListTile(
                title: const Text('Demo Mode', style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1a1a2e), fontSize: 14)),
                subtitle: Text('Use mobile camera instead', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                value: bleVM.demoMode,
                onChanged: bleVM.toggleDemoMode,
                activeColor: const Color(0xFF4f8ef7),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity, height: 52,
              child: ElevatedButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LiveTranslationScreen())),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4f8ef7), foregroundColor: Colors.white,
                  elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Continue', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
