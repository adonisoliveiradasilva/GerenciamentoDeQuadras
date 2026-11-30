import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../auth/login_page.dart';

class GuestModeBar extends StatelessWidget {
  const GuestModeBar({super.key});

  void _voltarParaLogin(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF1E65D0).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FaIcon(
                FontAwesomeIcons.userClock,
                size: 12,
                color: Color(0xFF1E65D0),
              ),
              SizedBox(width: 6),
              Text(
                'Modo convidado',
                style: TextStyle(
                  color: Color(0xFF1E65D0),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        TextButton.icon(
          onPressed: () => _voltarParaLogin(context),
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFF0D253F),
            backgroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: Colors.grey.shade300),
            ),
          ),
          icon: const FaIcon(
            FontAwesomeIcons.arrowRightToBracket,
            size: 13,
            color: Color(0xFF1E65D0),
          ),
          label: const Text(
            'Entrar',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
