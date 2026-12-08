import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const Color navy = Color(0xFF07162C);
  static const Color blue = Color(0xFF168BC5);

  // ================= OPEN SOCIAL LINKS =================

  Future<void> openLink(
    BuildContext context,
    String link,
  ) async {
    try {
      final opened = await launchUrl(
        Uri.parse(link),
        mode: LaunchMode.externalApplication,
      );

      if (!opened && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to open link'),
          ),
        );
      }
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to open link'),
        ),
      );
    }
  }

  // ================= MAIN SCREEN =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        title: const Text(
          'About AIG CARE',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          20, 10, 20, 30,
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ================= COMPANY LOGO =================

            Center(
              child: Image.asset(
                'assets/aig_care_logo.webp',
                width: 210,
                height: 210,
                fit: BoxFit.contain,
              ),
            ),

            const Center(
              child: Text(
                'A brand by AIG Technology',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                ),
              ),
            ),

            const SizedBox(height: 12),

            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.location_on_outlined,
                  color: blue,
                  size: 19,
                ),

                SizedBox(width: 5),

                Flexible(
                  child: Text(
                    'Ahmedabad, Gujarat, India',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.black54,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            const Divider(
              color: Color(0xFFEEEEEE),
            ),

            const SizedBox(height: 24),

            // ================= WHO WE ARE =================

            sectionTitle('Who we are'),

            const SizedBox(height: 12),

            paragraph(
              'AIG Care is a computer service and technical '
              'support brand by AIG Technology, based in '
              'Ahmedabad, Gujarat, providing reliable '
              'computer repair, maintenance, troubleshooting, '
              'and IT support services.',
            ),

            const SizedBox(height: 28),

            // ================= WHAT WE DO =================

            sectionTitle('What we do'),

            const SizedBox(height: 12),

            paragraph(
              'We aim to make computer servicing simple, '
              'convenient, and accessible for individuals, '
              'home users, and businesses. Our services '
              'include desktop computer diagnosis, hardware '
              'upgrades, software troubleshooting, component '
              'replacement, and other computer-related '
              'technical support.',
            ),

            const SizedBox(height: 20),

            // ================= SERVICE CARDS =================

            Row(
              children: [
                serviceCard(
                  Icons.desktop_windows_outlined,
                  'Computer\nDiagnosis',
                ),

                const SizedBox(width: 12),

                serviceCard(
                  Icons.memory,
                  'Hardware\nUpgrades',
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                serviceCard(
                  Icons.settings_outlined,
                  'Software\nSupport',
                ),

                const SizedBox(width: 12),

                serviceCard(
                  Icons.build_outlined,
                  'Component\nReplacement',
                ),
              ],
            ),

            const SizedBox(height: 30),

            // ================= OUR COMMITMENT =================

            sectionTitle('Our commitment'),

            const SizedBox(height: 12),

            paragraph(
              'Our focus is on dependable service, transparent '
              'pricing, convenient doorstep assistance, and '
              'customer satisfaction. Whether you need a '
              'one-time repair, regular maintenance, or '
              'technical assistance, AIG Care aims to provide '
              'practical solutions to keep your computer '
              'running smoothly.',
            ),

            const SizedBox(height: 28),

            // ================= OUR GOAL =================

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF07162C),
                    Color(0xFF123D63),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),

              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.track_changes_rounded,
                    size: 38,
                    color: Color(0xFF75D5FF),
                  ),

                  SizedBox(height: 14),

                  Text(
                    'Our goal',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 12),

                  Text(
                    'Our goal is to make professional '
                    'computer care easier, more reliable, '
                    'and more accessible for everyone.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      height: 1.7,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // ================= CONNECT WITH US =================

            sectionTitle('Connect with us'),

            const SizedBox(height: 8),

            paragraph(
              'Need assistance? Connect with our team.',
            ),

            const SizedBox(height: 18),

            // ================= WHATSAPP =================

            socialCard(
              context: context,
              icon: FontAwesomeIcons.whatsapp,
              title: 'WhatsApp',
              subtitle: 'Chat with our team',
              color: const Color(0xFF25D366),
              background: const Color(0xFFEAF9EF),
              link:
                  'https://api.whatsapp.com/send/?phone=918511693405',
            ),

            const SizedBox(height: 12),

            // ================= INSTAGRAM =================

            socialCard(
              context: context,
              icon: FontAwesomeIcons.instagram,
              title: 'Instagram',
              subtitle: '@aigtechnology',
              color: const Color(0xFFE1306C),
              background: const Color(0xFFFFF0F5),
              link:
                  'https://www.instagram.com/aigtechnology/',
            ),

            const SizedBox(height: 30),

            const Divider(
              color: Color(0xFFEEEEEE),
            ),

            const SizedBox(height: 22),

            // ================= FOOTER =================

            const Center(
              child: Text(
                'Powered by',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ),

            const SizedBox(height: 8),

            const Center(
              child: Text(
                'AIG TECHNOLOGY',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: navy,
                  letterSpacing: 1.2,
                ),
              ),
            ),

            const SizedBox(height: 12),

            const Center(
              child: Text(
                'Version 1.0.0',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ),

            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }

  // ================= SECTION TITLE =================

  Widget sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: navy,
      ),
    );
  }

  // ================= PARAGRAPH =================

  Widget paragraph(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 15,
        height: 1.8,
        color: Color(0xFF555555),
      ),
    );
  }

  // ================= SERVICE CARD =================

  Widget serviceCard(
    IconData icon,
    String title,
  ) {
    return Expanded(
      child: Container(
        height: 125,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF0F6FC),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFE3EDF7),
          ),
        ),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 34,
              color: blue,
            ),

            const SizedBox(height: 12),

            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: navy,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= SOCIAL MEDIA CARD =================

  Widget socialCard({
    required BuildContext context,
    required FaIconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required Color background,
    required String link,
  }) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(16),

      child: InkWell(
        borderRadius: BorderRadius.circular(16),

        onTap: () {
          openLink(context, link);
        },

        child: Padding(
          padding: const EdgeInsets.all(16),

          child: Row(
            children: [

              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(14),
                ),

                child: Center(
                  child: FaIcon(
                    icon,
                    color: Colors.white,
                    size: 29,
                  ),
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),

              Icon(
                Icons.chevron_right,
                color: color,
                size: 26,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
