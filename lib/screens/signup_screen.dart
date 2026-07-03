import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/auth_viewmodel.dart';
import 'splash_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> with SingleTickerProviderStateMixin {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final confirmPassCtrl = TextEditingController();
  bool loading = false;
  bool obscurePass = true;
  bool obscureConfirm = true;
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeIn);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  @override
  void dispose() { emailCtrl.dispose(); passCtrl.dispose(); confirmPassCtrl.dispose(); _animController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Color(0xFF1a1a2e), Color(0xFF16213e), Color(0xFF0f3460)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                children: [
                  const SizedBox(height: 36),
                  FadeTransition(opacity: _fadeAnim, child: const TransVisionLogo(size: 80)),
                  const SizedBox(height: 16),
                  FadeTransition(
                    opacity: _fadeAnim,
                    child: RichText(text: const TextSpan(children: [
                      TextSpan(text: 'Trans', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: 1)),
                      TextSpan(text: 'Vision', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: Color(0xFF7c5cbf), letterSpacing: 1)),
                    ])),
                  ),
                  const SizedBox(height: 32),
                  SlideTransition(
                    position: _slideAnim,
                    child: FadeTransition(
                      opacity: _fadeAnim,
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.white.withOpacity(0.1)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Create Account', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
                            const SizedBox(height: 4),
                            const Text('Join TransVision', style: TextStyle(fontSize: 13, color: Color(0x80FFFFFF))),
                            const SizedBox(height: 24),
                            _buildLabel('Email'),
                            const SizedBox(height: 6),
                            _buildTextField(controller: emailCtrl, hint: 'you@email.com', icon: Icons.email_outlined, obscure: false),
                            const SizedBox(height: 14),
                            _buildLabel('Password'),
                            const SizedBox(height: 6),
                            _buildTextField(
                              controller: passCtrl, hint: '••••••••', icon: Icons.lock_outline, obscure: obscurePass,
                              suffixIcon: IconButton(
                                icon: Icon(obscurePass ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.white38, size: 20),
                                onPressed: () => setState(() => obscurePass = !obscurePass),
                              ),
                            ),
                            const SizedBox(height: 14),
                            _buildLabel('Confirm Password'),
                            const SizedBox(height: 6),
                            _buildTextField(
                              controller: confirmPassCtrl, hint: '••••••••', icon: Icons.lock_outline, obscure: obscureConfirm,
                              suffixIcon: IconButton(
                                icon: Icon(obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.white38, size: 20),
                                onPressed: () => setState(() => obscureConfirm = !obscureConfirm),
                              ),
                            ),
                            const SizedBox(height: 28),
                            SizedBox(
                              width: double.infinity, height: 50,
                              child: ElevatedButton(
                                onPressed: loading ? null : _handleSignup,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF7c5cbf), foregroundColor: Colors.white,
                                  elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                                child: loading
                                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white)))
                                  : const Text('Create Account', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FadeTransition(
                    opacity: _fadeAnim,
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      const Text('Already have an account? ', style: TextStyle(color: Color(0x80FFFFFF), fontSize: 14)),
                      GestureDetector(
                        onTap: () => Navigator.pushReplacementNamed(context, '/login'),
                        child: const Text('Sign In', style: TextStyle(color: Color(0xFF7c5cbf), fontWeight: FontWeight.w600, fontSize: 14)),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Text(text, style: const TextStyle(fontSize: 13, color: Color(0xB3FFFFFF), fontWeight: FontWeight.w500));

  Widget _buildTextField({required TextEditingController controller, required String hint, required IconData icon, required bool obscure, Widget? suffixIcon}) {
    return TextField(
      controller: controller, obscureText: obscure,
      style: const TextStyle(color: Colors.white, fontSize: 15),
      decoration: InputDecoration(
        hintText: hint, hintStyle: const TextStyle(color: Color(0x40FFFFFF), fontSize: 15),
        prefixIcon: Icon(icon, color: Colors.white38, size: 20), suffixIcon: suffixIcon,
        filled: true, fillColor: Colors.white.withOpacity(0.08),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF7c5cbf), width: 1.5)),
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      ),
    );
  }

  Future<void> _handleSignup() async {
    if (emailCtrl.text.isEmpty || passCtrl.text.isEmpty || confirmPassCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }
    if (passCtrl.text != confirmPassCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Passwords do not match'), backgroundColor: Colors.red));
      return;
    }
    if (passCtrl.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password must be at least 6 characters'), backgroundColor: Colors.red));
      return;
    }
    setState(() => loading = true);
    final auth = Provider.of<AuthViewModel>(context, listen: false);
    final success = await auth.signUp(email: emailCtrl.text, password: passCtrl.text);
    setState(() => loading = false);
    if (success) {
      Navigator.pushReplacementNamed(context, '/pair');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(auth.error ?? 'Sign up failed'), backgroundColor: Colors.red));
    }
  }
}
