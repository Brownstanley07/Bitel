import 'package:flutter/material.dart';

class MtnNumericKeypad extends StatelessWidget {
  final Function(String) onDigitTap;
  final VoidCallback onBackspace;
  final bool showSecurityBanner;

  const MtnNumericKeypad({
    super.key,
    required this.onDigitTap,
    required this.onBackspace,
    this.showSecurityBanner = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF111111),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showSecurityBanner)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              color: const Color(0xFF181818),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(
                    Icons.verified_user_outlined,
                    size: 14,
                    color: Color(0xFFFCD402),
                  ),
                  SizedBox(width: 6),
                  Text(
                    'MTN Secure Numeric Keypad',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 2.15,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            children: [
              _buildKey('1', sub: ''),
              _buildKey('2', sub: 'ABC'),
              _buildKey('3', sub: 'DEF'),
              _buildKey('4', sub: 'GHI'),
              _buildKey('5', sub: 'JKL'),
              _buildKey('6', sub: 'MNO'),
              _buildKey('7', sub: 'PQRS'),
              _buildKey('8', sub: 'TUV'),
              _buildKey('9', sub: 'WXYZ'),
              const SizedBox(),
              _buildKey('0', sub: ''),
              _buildBackspaceKey(),
            ],
          ),
          SizedBox(
            height: MediaQuery.of(context).padding.bottom > 0
                ? MediaQuery.of(context).padding.bottom
                : 8,
          ),
        ],
      ),
    );
  }

  Widget _buildKey(String digit, {String sub = ''}) {
    return Material(
      color: const Color(0xFF222222),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: () => onDigitTap(digit),
        borderRadius: BorderRadius.circular(8),
        splashColor: const Color(0xFFFCD402).withValues(alpha: 0.25),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                digit,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              if (sub.isNotEmpty)
                Text(
                  sub,
                  style: const TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w600,
                    color: Colors.white38,
                    letterSpacing: 1.0,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackspaceKey() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onBackspace,
        borderRadius: BorderRadius.circular(8),
        child: const Center(
          child: Icon(
            Icons.backspace_outlined,
            size: 22,
            color: Color(0xFFFCD402),
          ),
        ),
      ),
    );
  }
}
