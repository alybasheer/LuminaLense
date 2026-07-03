import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:LuminaLense/viewmodels/auth_viewmodel.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthViewModel>(context);
    final username = auth.currentUser?.email.split('@').first ?? 'User';

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FF),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ── Gradient Header ──
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF4f8ef7), Color(0xFF7c5cbf)],
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(28), bottomRight: Radius.circular(28),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('Welcome,', style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14)),
                            Text(username, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700)),
                          ]),
                          GestureDetector(
                            onTap: () async {
                              await auth.signOut();
                              if (mounted) Navigator.pushReplacementNamed(context, '/login');
                            },
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                              child: const Icon(Icons.logout, color: Colors.white, size: 20),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // Stats row
                      Row(children: [
                        _statCard('0', 'Translations'),
                        const SizedBox(width: 12),
                        _statCard('0', 'Extracts'),
                        const SizedBox(width: 12),
                        _statCard('0', 'Saved'),
                      ]),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 28),

            // ── Feature Cards ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Quick Access', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1a1a2e))),
                ),
                const SizedBox(height: 14),
                _featureCard(context, icon: Icons.translate_rounded, title: 'Live Translation',
                    description: 'Capture & translate text in real-time', color: const Color(0xFF4f8ef7),
                    onTap: () => Navigator.pushNamed(context, '/live')),
                const SizedBox(height: 12),
                _featureCard(context, icon: Icons.sensors_rounded, title: 'Pair Device',
                    description: 'Connect your ESP32-CAM smart glasses', color: const Color(0xFF7c5cbf),
                    onTap: () => Navigator.pushNamed(context, '/pair')),
                const SizedBox(height: 12),
                _featureCard(context, icon: Icons.settings_rounded, title: 'Settings',
                    description: 'Customize your experience', color: const Color(0xFF00b4d8),
                    onTap: () => Navigator.pushNamed(context, '/settings')),
                const SizedBox(height: 32),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.18),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(children: [
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.7))),
        ]),
      ),
    );
  }

  Widget _featureCard(BuildContext context, {required IconData icon, required String title, required String description, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.withOpacity(0.1)),
        ),
        child: Row(children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Color(0xFF1a1a2e))),
            const SizedBox(height: 3),
            Text(description, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
          ])),
          Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey.shade300, size: 14),
        ]),
      ),
    );
  }
}