import 'package:flutter/material.dart';

// Sample activity for presentation until verified transaction data is wired in.
class BitelLiveActivityStrip extends StatefulWidget {
  const BitelLiveActivityStrip({super.key});

  @override
  State<BitelLiveActivityStrip> createState() => _BitelLiveActivityStripState();
}

class _BitelLiveActivityStripState extends State<BitelLiveActivityStrip>
    with SingleTickerProviderStateMixin {
  static const _yellow = Color(0xFFFCD402);
  static const _green = Color(0xFF35C979);
  static const _red = Color(0xFFEF5962);
  static const _itemWidth = 198.0;
  static const _events = <_Activity>[
    _Activity('Chinedu', '0803***4821', 'Deposit', '₦10,000', 'gtbank.com'),
    _Activity('Amina', '0816***9074', 'Airtime', '₦50,000',
        'assets/icons/networks/mtn.png'),
    _Activity(
        'Tunde', '0906***3158', 'Withdrawal', '₦120,000', 'accessbankplc.com'),
    _Activity('Ngozi', '0703***7642', 'Data', '₦250,000',
        'assets/icons/networks/glo.png'),
    _Activity(
        'Ibrahim', '0806***1935', 'Deposit', '₦500,000', 'zenithbank.com'),
    _Activity('Kemi', '0813***6280', 'Airtime', '₦1,250,000',
        'assets/icons/networks/airtel.png'),
    _Activity(
        'Emeka', '0913***5407', 'Withdrawal', '₦2,400,000', 'ubagroup.com'),
    _Activity('Zainab', '0805***8716', 'Data', '₦4,800,000',
        'assets/icons/networks/t2.png'),
    _Activity('Femi', '0810***2369', 'Deposit', '₦7,500,000', 'kuda.com'),
    _Activity('Blessing', '0903***7148', 'Withdrawal', '₦10,500,000',
        'firstbanknigeria.com'),
    _Activity('Sadiq', '0802***4593', 'Airtime', '₦13,800,000',
        'assets/icons/networks/glo.png'),
    _Activity('Chioma', '0814***6825', 'Deposit', '₦20,000,000', 'fcmb.com'),
  ];

  AnimationController? _tickerController;

  AnimationController get _tickerMotion => _tickerController ??=
      (AnimationController(vsync: this, duration: const Duration(seconds: 72))
        ..repeat());

  @override
  void initState() {
    super.initState();
    _tickerMotion;
  }

  @override
  void dispose() {
    _tickerController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cycleWidth = _events.length * _itemWidth;
    return Container(
      height: 50,
      margin: const EdgeInsets.fromLTRB(10, 3, 10, 0),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF353535), Color(0xFF202020), Color(0xFF111111)],
        ),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: const Color(0xFF474747), width: .7),
        boxShadow: const [
          BoxShadow(color: Color(0x663A3A3A), blurRadius: 16, spreadRadius: 1),
          BoxShadow(
              color: Color(0x99000000), blurRadius: 12, offset: Offset(0, 5)),
        ],
      ),
      child: ClipRect(
        child: LayoutBuilder(
          builder: (context, constraints) => AnimatedBuilder(
            animation: _tickerMotion,
            builder: (context, child) => Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned(
                  left: -cycleWidth * _tickerMotion.value,
                  top: 0,
                  height: constraints.maxHeight,
                  width: cycleWidth * 2,
                  child: child!,
                ),
              ],
            ),
            child: Row(
              children: [..._events.map(_item), ..._events.map(_item)],
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(_Activity event) {
    final color = switch (event.type) {
      'Deposit' => _green,
      'Withdrawal' => _red,
      _ => _yellow,
    };
    final mark = event.mark.startsWith('assets/')
        ? Image.asset(event.mark, width: 23, height: 23, fit: BoxFit.contain)
        : Image.network(
            'https://www.google.com/s2/favicons?domain=${event.mark}&sz=128',
            width: 23,
            height: 23,
            errorBuilder: (_, __, ___) =>
                Icon(Icons.account_balance_rounded, color: color, size: 19),
          );
    return SizedBox(
      width: _itemWidth,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Row(children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
                color: Colors.white, shape: BoxShape.circle),
            child: ClipOval(child: mark),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${event.name} · ${event.phone}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 10)),
                const SizedBox(height: 2),
                Text('${event.type}  ${event.amount}',
                    style: TextStyle(
                        color: color,
                        fontSize: 11,
                        fontWeight: FontWeight.w800)),
              ],
            ),
          ),
          Icon(
            event.type == 'Withdrawal'
                ? Icons.arrow_downward_rounded
                : event.type == 'Deposit'
                    ? Icons.arrow_upward_rounded
                    : Icons.trending_flat_rounded,
            color: color,
            size: 15,
          ),
        ]),
      ),
    );
  }
}

class _Activity {
  const _Activity(this.name, this.phone, this.type, this.amount, this.mark);
  final String name;
  final String phone;
  final String type;
  final String amount;
  final String mark;
}
