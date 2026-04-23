import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../game_engine.dart';
import '../utils/audio_manager.dart';
import '../utils/theme.dart';

class PrivacyPolicyOverlay extends StatelessWidget {
  final Game game;
  const PrivacyPolicyOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black,
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600, maxHeight: 800),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.black,
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black,
                  border: Border.all(color: const Color(0xFF00FF00), width: 2),
                ),
                child: const Text(
                  'PRIVACY POLICY',
                  style: TextStyle(
                    fontFamily: 'Press Start 2P',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF00FF00),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              // Scrollable Content
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      _SectionHeader('1. Introduction'),
                      _PolicyText(
                        'This Privacy Policy explains how Air Dodge ("we", "us", or "our") collects, uses, and discloses information about you when you use our mobile application (the "App"). '
                        'By using the App, you consent to the processing of your information as described in this Privacy Policy.'
                      ),

                      _SectionHeader('2. Information Collection and Use'),
                      _PolicyText(
                        'We collect certain information automatically when you use the App, including:\n'
                        '• Device Information: Hardware model, operating system version, unique device identifiers (Advertising ID), and mobile network information.\n'
                        '• Usage Information: Game progress, scores, high scores, shards collected, and interactions with advertisements.\n'
                        '• Local Storage: Game data is stored locally on your device and is not transmitted to our servers.'
                      ),
                      
                      _SectionHeader('3. Third-Party Services'),
                      _PolicyText(
                        'We use third-party services that may collect information used to identify you. These services operate under their own privacy policies:\n\n'
                        '• Google Mobile Ads SDK (AdMob): Used to display advertisements. AdMob may use device identifiers to personalize ads and analytics. You can opt out of personalized ads in your device settings.\n'
                        '• Google User Messaging Platform (UMP): Used to manage consent for personalized advertising.\n'
                        '• Flame Engine: The game engine used to build this App.'
                      ),
                      
                      _SectionHeader('4. Data Security'),
                      _PolicyText(
                        'We take reasonable measures to help protect information about you from loss, theft, misuse and unauthorized access, disclosure, alteration and destruction. '
                        'However, no internet transmission is completely secure, and we cannot guarantee absolute security. '
                        'All game data is stored locally on your device and is not transmitted to external servers.'
                      ),

                      _SectionHeader('5. Children\'s Privacy'),
                      _PolicyText(
                        'Our App is not directed to children under the age of 13 (or 16 in the European Economic Area). '
                        'We do not knowingly collect personal information from children. If you are a parent or guardian and believe your child has provided us with personal information, '
                        'please contact us immediately, and we will take steps to remove such information.'
                      ),

                      _SectionHeader('6. Changes to This Policy'),
                      _PolicyText(
                        'We may update our Privacy Policy from time to time. We will notify you of any changes by posting the new Privacy Policy on this page. '
                        'You are advised to review this Privacy Policy periodically for any changes. Continued use of the App after changes constitutes acceptance of the updated policy.'
                      ),

                      _SectionHeader('7. Contact Us'),
                      _PolicyText(
                        'If you have any questions about this Privacy Policy, please contact us at:\n'
                        'hrano10000@gmail.com\n\n'
                        'Last updated: April 2026'
                      ),
                      SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Close Button
              _CloseButton(onTap: () {
                AudioManager().play('menu_tap');
                (game as AirDodgeGame).overlays.remove('PrivacyPolicy');
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'Press Start 2P',
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Color(0xFF00FF00),
        ),
      ),
    );
  }
}

class _PolicyText extends StatelessWidget {
  final String text;
  const _PolicyText(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'Press Start 2P',
          fontSize: 10,
          color: Colors.white,
          height: 1.6,
        ),
      ),
    );
  }
}

class _CloseButton extends StatelessWidget {
  final VoidCallback? onTap;
  const _CloseButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 48),
        decoration: BoxDecoration(
          color: const Color(0xFF00FF00),
          border: Border.all(color: Colors.black, width: 2),
        ),
        child: const Text(
          'CLOSE',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Press Start 2P',
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ),
    );
  }
}
