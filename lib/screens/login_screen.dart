import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const blue = Color(0xFF168BC5);
  static const navy = Color(0xFF07162C);
  final formKey = GlobalKey<FormState>();
  final mobile = TextEditingController();
  final password = TextEditingController();
  bool useOtp = true;
  bool hidePassword = true;

  @override
  void dispose() {
    mobile.dispose();
    password.dispose();
    super.dispose();
  }

  void pending(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('$feature will be available after authentication is connected.'),
    ));
  }

  Future<void> support() async {
    try {
      final opened = await launchUrl(
        Uri.parse('https://api.whatsapp.com/send/?phone=918511693405'),
        mode: LaunchMode.externalApplication,
      );
      if (opened) return;
    } catch (_) {}
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Unable to open WhatsApp')),
    );
  }

  InputDecoration field(String hint, IconData icon, {Widget? suffix, String? prefix}) {
    return InputDecoration(
      hintText: hint, prefixIcon: Icon(icon), prefixText: prefix,
      suffixIcon: suffix, filled: true, fillColor: const Color(0xFFF4F6FA),
      counterText: '',
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFDDE4EB))),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFDDE4EB))),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white, surfaceTintColor: Colors.white,
        foregroundColor: navy, title: const Text('Customer access'),
        actions: const [Padding(padding: EdgeInsets.only(right: 20),
          child: Icon(Icons.verified_user_outlined, color: blue))]),
      body: SafeArea(child: Center(child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 30),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440),
          child: Form(key: formKey, child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: Image.asset('assets/aig_care_logo.webp', width: 150, height: 150, fit: BoxFit.contain)),
              const Text('YOUR PERSONAL TECH CARE PARTNER', textAlign: TextAlign.center,
                style: TextStyle(color: blue, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 1)),
              const SizedBox(height: 30),
              const Text('Welcome to AIG Care!', style: TextStyle(color: navy, fontSize: 26, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('Expert computer care is just one login away.', style: TextStyle(color: Colors.black54, fontSize: 15)),
              const SizedBox(height: 24),
              SegmentedButton<bool>(segments: const [
                ButtonSegment(value: true, label: Text('Mobile OTP'), icon: Icon(Icons.sms_outlined)),
                ButtonSegment(value: false, label: Text('Password'), icon: Icon(Icons.lock_outline)),
              ], selected: {useOtp}, onSelectionChanged: (v) => setState(() {useOtp = v.first; password.clear();})),
              const SizedBox(height: 24),
              const Text('Mobile number', style: TextStyle(fontWeight: FontWeight.w600, color: navy)),
              const SizedBox(height: 8),
              TextFormField(controller: mobile, keyboardType: TextInputType.phone,
                maxLength: 10, inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: field('Enter mobile number', Icons.phone_android, prefix: '+91 '),
                validator: (v) => RegExp(r'^[6-9][0-9]{9}$').hasMatch(v ?? '') ? null : 'Enter a valid 10-digit mobile number'),
              if (!useOtp) ...[
                const SizedBox(height: 18),
                const Text('Password', style: TextStyle(fontWeight: FontWeight.w600, color: navy)),
                const SizedBox(height: 8),
                TextFormField(controller: password, obscureText: hidePassword,
                  decoration: field('Enter password', Icons.lock_outline, suffix: IconButton(
                    onPressed: () => setState(() => hidePassword = !hidePassword),
                    icon: Icon(hidePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined))),
                  validator: (v) => (v ?? '').isEmpty ? 'Enter your password' : null),
                Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () => pending('Password reset'), child: const Text('Forgot password?'))),
              ],
              const SizedBox(height: 20),
              SizedBox(height: 58, child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: blue, foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                onPressed: () {if (formKey.currentState!.validate()) pending(useOtp ? 'OTP verification' : 'Password login');},
                icon: const Icon(Icons.shield_outlined),
                label: Text(useOtp ? 'Get Secure OTP' : 'Secure Login', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)))),
              const SizedBox(height: 22),
              const Row(children: [Expanded(child: Divider()), Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('OR CONTINUE WITH', style: TextStyle(fontSize: 11, color: Colors.black54))), Expanded(child: Divider())]),
              const SizedBox(height: 16),
              OutlinedButton.icon(onPressed: () => pending('Google Sign-In'), icon: const Text('G', style: TextStyle(fontSize: 23, color: blue, fontWeight: FontWeight.bold)),
                label: const Text('Continue with Google'), style: OutlinedButton.styleFrom(minimumSize: const Size(0, 54), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)))),
              const SizedBox(height: 24),
              Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: const Color(0xFFEFF8FC), borderRadius: BorderRadius.circular(16)),
                child: const Row(children: [Icon(Icons.verified_user_outlined, color: blue, size: 30), SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Your privacy matters', style: TextStyle(fontWeight: FontWeight.bold, color: navy)), SizedBox(height: 4), Text('Authentication setup is in progress.', style: TextStyle(color: Colors.black54, fontSize: 12))]))])),
              const SizedBox(height: 20),
              TextButton.icon(onPressed: support, icon: const Icon(Icons.headset_mic_outlined, color: blue), label: const Text('Contact Support', style: TextStyle(color: blue))),
              const Text('Powered by AIG TECHNOLOGY', textAlign: TextAlign.center, style: TextStyle(color: Colors.black45, fontSize: 12)),
            ],
          )),
        ),
      ))),
    );
  }
}
