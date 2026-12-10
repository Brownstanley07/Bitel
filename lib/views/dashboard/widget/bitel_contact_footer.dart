import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import '../../../base/utils/env_config.dart';

class BitelContactFooter extends StatelessWidget {
  const BitelContactFooter({super.key});

  static const _yellow = Color(0xFFFCD402);

  Future<Map<String, String>> _values() async {
    const keys = [
      'CORPORATE_ADDRESS',
      'DIRECTIONS_URL',
      'WHATSAPP_URL',
      'FACEBOOK_URL',
      'SUPPORT_EMAIL',
      'SUPPORT_PHONE',
    ];
    final values = await Future.wait(keys.map(EnvConfig.get));
    return {for (var i = 0; i < keys.length; i++) keys[i]: values[i]};
  }

  Future<void> _open(String value, {String prefix = ''}) async {
    if (value.trim().isEmpty) return;
    final target = prefix.isNotEmpty && !value.startsWith(prefix)
        ? '$prefix$value'
        : value;
    await InAppBrowser.openWithSystemBrowser(url: WebUri(target));
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, String>>(
        future: _values(),
        builder: (context, snapshot) {
          final data = snapshot.data ?? const <String, String>{};
          final address = data['CORPORATE_ADDRESS'] ?? '';
          return Column(
            children: [
              _divider('Corporate Address'),
              const SizedBox(height: 14),
              Text(
                address,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.white70, fontSize: 12.5, height: 1.5),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: () => _open(data['DIRECTIONS_URL'] ?? ''),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Get Direction ',
                        style: TextStyle(
                            color: _yellow,
                            fontSize: 13,
                            fontWeight: FontWeight.w700)),
                    Icon(Icons.location_on_outlined, color: _yellow, size: 17),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              _divider('Contact us on'),
              const SizedBox(height: 14),
              _contactCard([
                _ContactAction(Icons.phone_in_talk_outlined, 'WhatsApp',
                    () => _open(data['WHATSAPP_URL'] ?? '')),
                _ContactAction(Icons.facebook_rounded, 'Facebook',
                    () => _open(data['FACEBOOK_URL'] ?? '')),
                _ContactAction(
                    Icons.mail_outline_rounded,
                    'Email',
                    () =>
                        _open(data['SUPPORT_EMAIL'] ?? '', prefix: 'mailto:')),
              ]),
              const SizedBox(height: 22),
              _divider('Contact us on'),
              const SizedBox(height: 14),
              _contactCard([
                _ContactAction(
                    Icons.mail_outline_rounded,
                    'Write to us',
                    () =>
                        _open(data['SUPPORT_EMAIL'] ?? '', prefix: 'mailto:')),
                _ContactAction(Icons.call_outlined, 'Call us',
                    () => _open(data['SUPPORT_PHONE'] ?? '', prefix: 'tel:')),
              ]),
            ],
          );
        },
      );

  Widget _divider(String title) => Row(children: [
        Expanded(child: Container(height: .8, color: Colors.white24)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(title,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600)),
        ),
        Expanded(child: Container(height: .8, color: Colors.white24)),
      ]);

  Widget _contactCard(List<_ContactAction> actions) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 17),
        decoration: BoxDecoration(
          color: const Color(0xFF141414),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Row(
          children: [
            for (var index = 0; index < actions.length; index++) ...[
              if (index > 0)
                Container(width: 1, height: 31, color: Colors.white24),
              Expanded(
                child: InkWell(
                  onTap: actions[index].onTap,
                  child: Column(
                    children: [
                      Icon(actions[index].icon, color: Colors.white, size: 19),
                      const SizedBox(height: 8),
                      Text(actions[index].label,
                          style: const TextStyle(
                              color: Colors.white60, fontSize: 11)),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      );
}

class _ContactAction {
  const _ContactAction(this.icon, this.label, this.onTap);
  final IconData icon;
  final String label;
  final VoidCallback onTap;
}
