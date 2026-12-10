import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'mtn_payment_summary_screen.dart';
import '../../../base/utils/local_storage.dart';
import '../../../base/api/services/vtuagent_service.dart';
import '../../../base/api/services/deposit_service.dart';
import '../../../base/api/services/free_data_bonus_service.dart';
import '../../shared/bitel_success_screen.dart';
import '../../../base/widgets/vtu_network_logo.dart';

// ─────────────────────────────────────────────────────────────────────────────
// MTN Play Tab Screen (Dark/Yellow MTN Theme)
// ─────────────────────────────────────────────────────────────────────────────
class MtnPlayScreen extends StatelessWidget {
  const MtnPlayScreen({super.key});

  static const Color _yellow = Color(0xFFFCD402);

  @override
  Widget build(BuildContext context) {
    final items = [
      ('PlayZone', 'Stream & play mobile games', Icons.sports_esports_rounded),
      ('Music+', 'Millions of African & global hits', Icons.music_note_rounded),
      ('Lucky Number', 'N200,000,000 Season 2 Jackpot', Icons.stars_rounded),
      ('MTN TV', 'Watch live channels & movies', Icons.live_tv_rounded),
    ];

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
              children: [
                const Text(
                  'Play',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Entertainment, games and exclusive rewards on myMTN',
                  style: TextStyle(color: Colors.white60, fontSize: 13.5),
                ),
                const SizedBox(height: 20),
                ...items.map(
                  (e) => Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF141414),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.08)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: _yellow,
                          ),
                          child: Icon(e.$3, color: Colors.black, size: 24),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                e.$1,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                e.$2,
                                style: const TextStyle(
                                  color: Color(0xFF8C8C8C),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded,
                            color: _yellow, size: 22),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// MTN Buy Airtime Screen
// ─────────────────────────────────────────────────────────────────────────────
class MtnAirtimeScreen extends StatefulWidget {
  const MtnAirtimeScreen({super.key});

  @override
  State<MtnAirtimeScreen> createState() => _MtnAirtimeScreenState();
}

class _MtnAirtimeScreenState extends State<MtnAirtimeScreen> {
  static const Color _yellow = Color(0xFFFCD402);
  int _tabIndex = 0;
  bool _gistplusSelected = false;
  final _phoneCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  late VtuNetwork _network;
  Future<double> _earningsFuture = DepositService.earningBalance();

  final List<int> _quickAmounts = const [500, 1000, 2000, 5000, 10000];
  bool get _hasAirtimeEntry =>
      _amountCtrl.text.trim().isNotEmpty || _phoneCtrl.text.trim().isNotEmpty;
  bool get _canProceed =>
      RegExp(r'^0[789][01]\d{8}$').hasMatch(_phoneCtrl.text.trim()) &&
      (double.tryParse(_amountCtrl.text.replaceAll(',', '').trim()) ?? 0) > 0;

  // VTUAgent's API tier currently returns 3% airtime commission for each
  // supported Nigerian network. The customer still pays face value; this is
  // the provider-side discount/commission credited to Bitel.
  double get _providerDiscountRate => 0.03;

  double get _providerDiscount {
    final amount = double.tryParse(_amountCtrl.text.trim()) ?? 0;
    return amount * _providerDiscountRate;
  }

  double get _amountToPay {
    final amount = double.tryParse(_amountCtrl.text.trim()) ?? 0;
    return (amount - _providerDiscount).clamp(0, double.infinity);
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    final id = Get.arguments is Map
        ? (Get.arguments as Map)['network']?.toString()
        : null;
    _network = VtuAgentService.byId(id);
  }

  void _pickNetwork() {
    Get.bottomSheet(Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          decoration: const BoxDecoration(
              color: Color(0xFF202020),
              borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              children: VtuAgentService.supportedNetworks
                  .map((network) => ListTile(
                        leading: VtuNetworkLogo(
                            network: network,
                            size: 42,
                            selected: network.id == _network.id),
                        title: Text(network.name,
                            style: const TextStyle(color: Colors.white)),
                        trailing: network.id == _network.id
                            ? const Icon(Icons.check_circle, color: _yellow)
                            : null,
                        onTap: () {
                          setState(() => _network = network);
                          Get.back();
                        },
                      ))
                  .toList()),
        )));
  }

  void _addPresetAmount(int add) {
    final current =
        double.tryParse(_amountCtrl.text.replaceAll(',', '').trim()) ?? 0;
    final next = (current + add).toInt();
    setState(() {
      _amountCtrl.text = next.toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          SafeArea(
            top: false,
            child: Column(
              children: [
                // ── App Bar ──────────────────────────────────────────────────
                Container(
                  decoration: const BoxDecoration(
                      gradient: LinearGradient(
                          colors: [Color(0xFF292929), Color(0xFF101010)])),
                  padding: EdgeInsets.fromLTRB(
                      8, MediaQuery.paddingOf(context).top + 6, 16, 10),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new,
                            color: Colors.white, size: 20),
                        onPressed: () => Get.back(),
                      ),
                      const Expanded(
                        child: Text(
                          'Buy Airtime',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 40),
                    ],
                  ),
                ),

                FutureBuilder<double>(
                  future: _earningsFuture,
                  builder: (context, snapshot) => Container(
                    margin: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF141414),
                      borderRadius: BorderRadius.circular(12),
                      border:
                          Border.all(color: Colors.white.withValues(alpha: .1)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Available earnings',
                            style:
                                TextStyle(color: Colors.white70, fontSize: 13)),
                        Text(
                            snapshot.hasData
                                ? '₦${snapshot.data!.toStringAsFixed(2)}'
                                : 'Loading...',
                            style: const TextStyle(
                                color: _yellow,
                                fontSize: 14,
                                fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
                // ── Segmented Tab Bar ────────────────────────────────────────
                // ── Scrollable Body ──────────────────────────────────────────
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(14, 18, 14, 96),
                    children: [
                      Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                            color: const Color(0xFF141414),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color: Colors.white.withValues(alpha: .1))),
                        child: Row(children: [
                          GestureDetector(
                            onTap: _pickNetwork,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                VtuNetworkLogo(
                                    network: _network,
                                    size: 42,
                                    selected: true),
                                const Icon(Icons.keyboard_arrow_down,
                                    color: Colors.white54, size: 18),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                              child: TextField(
                                  controller: _phoneCtrl,
                                  keyboardType: TextInputType.phone,
                                  onChanged: (_) => setState(() {}),
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700),
                                  decoration: const InputDecoration(
                                      hintText: 'Enter phone number',
                                      hintStyle:
                                          TextStyle(color: Colors.white38),
                                      border: InputBorder.none))),
                        ]),
                      ),
                      if (_tabIndex == 1) ...[
                        Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF141414),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.10),
                            ),
                          ),
                          child: TextField(
                            controller: _phoneCtrl,
                            keyboardType: TextInputType.phone,
                            onChanged: (_) => setState(() {}),
                            style: const TextStyle(
                                color: Colors.white, fontSize: 14.5),
                            decoration: const InputDecoration(
                              hintText: 'Enter recipient phone number',
                              hintStyle: TextStyle(color: Colors.white38),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ],

                      // ── Amount Input Card ──────────────────────────────────
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF141414),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text(
                                  'Enter amount:',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const Spacer(),
                                const Text(
                                  'Min : ₦50',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Container(
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 8),
                                  width: 1,
                                  height: 14,
                                  color: Colors.white38,
                                ),
                                const Text(
                                  'Max : ₦150,000',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Container(
                              height: 1,
                              color: Colors.white.withValues(alpha: 0.08),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Text(
                                  '₦ ',
                                  style: TextStyle(
                                    color: Color(0xFF9E9E9E),
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Expanded(
                                  child: TextField(
                                    controller: _amountCtrl,
                                    keyboardType: TextInputType.number,
                                    onChanged: (_) => setState(() {}),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    decoration: const InputDecoration(
                                      hintText: '0.00',
                                      hintStyle: TextStyle(
                                        color: Color(0xFF8C8C8C),
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      isDense: true,
                                      border: InputBorder.none,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      if (_amountCtrl.text.trim().isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Provider selling rate',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.62),
                                fontSize: 12.5,
                              ),
                            ),
                            Text(
                              '₦${double.tryParse(_amountCtrl.text.trim())?.toStringAsFixed(2) ?? '0.00'}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Provider discount (3%)',
                              style: TextStyle(
                                color: Colors.white60,
                                fontSize: 12.5,
                              ),
                            ),
                            Text(
                              '₦${_providerDiscount.toStringAsFixed(2)}',
                              style: const TextStyle(
                                color: Color(0xFF2FA866),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'You will pay',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '₦${_amountToPay.toStringAsFixed(2)}',
                              style: const TextStyle(
                                color: _yellow,
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ],

                      const SizedBox(height: 18),

                      // ── Preset Chips Row ───────────────────────────────────
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: _quickAmounts
                            .map(
                              (amt) => GestureDetector(
                                onTap: () => _addPresetAmount(amt),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF141414),
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: Text(
                                    '+₦$amt',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            )
                            .toList(growable: false),
                      ),

                      const SizedBox(height: 20),

                      // ── MTN GISTPLUS Card ──────────────────────────────────
                      GestureDetector(
                        onTap: () => setState(
                            () => _gistplusSelected = !_gistplusSelected),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0xFF2B2B2B),
                                Color(0xFF141414),
                              ],
                            ),
                            border: Border.all(
                              color: _gistplusSelected
                                  ? _yellow
                                  : Colors.white.withValues(alpha: 0.28),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Network airtime offers',
                                    style: TextStyle(
                                      color: Color(0xFF9E9E9E),
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Container(
                                    width: 20,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: _gistplusSelected
                                          ? _yellow
                                          : Colors.transparent,
                                      border: Border.all(
                                        color: _gistplusSelected
                                            ? _yellow
                                            : Colors.white38,
                                        width: 1.8,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'Recharge any supported network instantly with reliable delivery and clear pricing.',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13.5,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      if (_hasAirtimeEntry) ...[
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _canProceed
                                ? () => Get.to(
                                      () => MtnPaymentSummaryScreen(
                                        title: 'Airtime Top Up',
                                        isBundle: false,
                                        price: _amountCtrl.text.trim().isEmpty
                                            ? '0.00'
                                            : _amountToPay.toStringAsFixed(2),
                                        phone: _phoneCtrl.text.trim(),
                                        network: _network.id,
                                      ),
                                      transition: Transition.rightToLeft,
                                    )
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _yellow,
                              foregroundColor: Colors.black,
                              elevation: 0,
                              shape: const StadiumBorder(),
                            ),
                            child: const Text('Proceed',
                                style: TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w800)),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// MTN Data Bundles Screen
// ─────────────────────────────────────────────────────────────────────────────
class _BundleLoadingShimmer extends StatefulWidget {
  const _BundleLoadingShimmer();

  @override
  State<_BundleLoadingShimmer> createState() => _BundleLoadingShimmerState();
}

class _BundleLoadingShimmerState extends State<_BundleLoadingShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget bar(double width, {double height = 14}) => Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: const Color(0xFF303942),
            borderRadius: BorderRadius.circular(8),
          ),
        );

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => Column(
        children: List.generate(
            3,
            (index) => Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.fromLTRB(14, 17, 14, 15),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                      const Color(0xFF131E29),
                      Color.lerp(
                          const Color(0xFF17202A),
                          const Color(0xFF374047),
                          (_controller.value - index * .13)
                              .abs()
                              .clamp(0.0, 1.0))!,
                      const Color(0xFF312420),
                    ]),
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        bar(175, height: 20),
                        const SizedBox(height: 26),
                        Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              bar(68),
                              bar(68),
                              bar(68),
                            ]),
                        const SizedBox(height: 14),
                        Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              bar(75, height: 19),
                              bar(55, height: 19),
                              bar(65, height: 19),
                            ]),
                        const SizedBox(height: 27),
                        Row(children: [
                          Expanded(child: bar(double.infinity, height: 40)),
                          const SizedBox(width: 12),
                          Expanded(child: bar(double.infinity, height: 40)),
                        ]),
                      ]),
                )),
      ),
    );
  }
}

class MtnDataScreen extends StatefulWidget {
  const MtnDataScreen({
    super.key,
    this.redeemFreeData = false,
    this.initialNetwork,
  });

  final bool redeemFreeData;
  final String? initialNetwork;

  @override
  State<MtnDataScreen> createState() => _MtnDataScreenState();
}

class _MtnDataScreenState extends State<MtnDataScreen> {
  static const Color _yellow = Color(0xFFFCD402);
  String _bundleType = 'Data Bundles';
  final _phoneFocus = FocusNode();
  String _price(String raw) {
    final value = num.tryParse(raw.replaceAll(',', ''));
    return value == null ? raw : NumberFormat('#,##0.##').format(value);
  }

  Widget _planMetric(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icon, size: 14, color: Colors.white38),
            const SizedBox(width: 5),
            Flexible(
                child: Text(label,
                    overflow: TextOverflow.ellipsis,
                    style:
                        const TextStyle(color: Colors.white54, fontSize: 11)))
          ]),
          const SizedBox(height: 8),
          Text(value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700)),
        ]),
      );
  String? _selectedNetwork;
  String? _selectedCategory;
  final _phoneCtrl = TextEditingController();
  final _categoryScrollCtrl = ScrollController();
  late Future<List<VtuDataPlan>> _plansFuture;
  late Future<int> _allowanceFuture;
  int _allowanceMb = 0;
  bool _redeeming = false;
  String? _pendingRedemption;

  int? _planSizeMb(String name) {
    final match =
        RegExp(r'\b(\d+(?:\.\d+)?)\s*(MB|GB|TB)\b', caseSensitive: false)
            .firstMatch(name);
    if (match == null) return null;
    final factor = switch (match.group(2)!.toUpperCase()) {
      'GB' => 1000,
      'TB' => 1000000,
      _ => 1
    };
    return ((double.tryParse(match.group(1)!) ?? 0) * factor).round();
  }

  Future<void> _redeem(VtuDataPlan plan) async {
    if (_redeeming) return;
    if (_pendingRedemption != null) {
      await _checkRedemption();
      return;
    }
    if (!RegExp(r'^0[789][01]\d{8}$').hasMatch(_phoneCtrl.text.trim())) {
      Get.snackbar(
          'Phone number needed', 'Enter a valid Nigerian mobile number.');
      return;
    }
    setState(() => _redeeming = true);
    try {
      final result = await FreeDataBonusService.redeem(
          planId: plan.id,
          network: _selectedNetwork!,
          phone: _phoneCtrl.text.trim());
      _pendingRedemption = result.status == 'pending' ? result.reference : null;
      if (result.status == 'successful') {
        DepositService.balanceRevision.value++;
        Get.off(() => BitelSuccessScreen(
            message: 'Your free data redemption was successful',
            destination: _phoneCtrl.text.trim(),
            transactionId: result.reference,
            paymentMethod: 'Free Data Bonus',
            amount: num.tryParse(plan.price)));
      } else if (result.status == 'pending') {
        Get.snackbar('Redemption pending',
            'Delivery is processing. Tap Check status to confirm it.');
      } else {
        Get.snackbar(
            'Redemption failed', 'Your free data allowance was restored.');
      }
      if (mounted)
        setState(
            () => _allowanceFuture = FreeDataBonusService.remainingMegabytes());
    } catch (error) {
      Get.snackbar('Could not redeem data',
          error.toString().replaceFirst('Bad state: ', ''));
    } finally {
      if (mounted) setState(() => _redeeming = false);
    }
  }

  Future<void> _checkRedemption() async {
    final reference = _pendingRedemption;
    if (reference == null) return;
    try {
      final status = await FreeDataBonusService.redemptionStatus(reference);
      if (status == 'successful') {
        _pendingRedemption = null;
        DepositService.balanceRevision.value++;
        Get.off(() => BitelSuccessScreen(
            message: 'Your free data redemption was successful',
            destination: _phoneCtrl.text.trim(),
            transactionId: reference,
            paymentMethod: 'Free Data Bonus'));
      } else if (status == 'failed') {
        _pendingRedemption = null;
        Get.snackbar(
            'Redemption failed', 'Your free data allowance was restored.');
      } else {
        Get.snackbar('Still processing', 'Check again shortly.');
      }
      if (mounted)
        setState(
            () => _allowanceFuture = FreeDataBonusService.remainingMegabytes());
    } catch (error) {
      Get.snackbar('Status unavailable', error.toString());
    }
  }

  @override
  void initState() {
    super.initState();
    _plansFuture = VtuAgentService.fetchDataPlans();
    _allowanceFuture = widget.redeemFreeData
        ? FreeDataBonusService.remainingMegabytes()
        : Future.value(0);
    final id = Get.arguments is Map
        ? (Get.arguments as Map)['network']?.toString()
        : null;
    _selectedNetwork = widget.initialNetwork ?? id ?? 'mtn';
    _phoneCtrl.text = LocalStorage.phoneNumber;
  }

  void _retryPlans() => setState(() {
        _plansFuture = VtuAgentService.fetchDataPlans();
      });

  void _pickNetwork() {
    Get.bottomSheet(Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          decoration: const BoxDecoration(
              color: Color(0xFF202020),
              borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              children: VtuAgentService.supportedNetworks
                  .map((network) => ListTile(
                        leading: VtuNetworkLogo(
                            network: network,
                            size: 42,
                            selected: network.id == _selectedNetwork),
                        title: Text(network.name,
                            style: const TextStyle(color: Colors.white)),
                        trailing: network.id == _selectedNetwork
                            ? const Icon(Icons.check_circle, color: _yellow)
                            : null,
                        onTap: () {
                          setState(() {
                            _selectedNetwork = network.id;
                            _selectedCategory = null;
                          });
                          Get.back();
                        },
                      ))
                  .toList()),
        )));
  }

  List<VtuDataPlan> _visiblePlans(List<VtuDataPlan> plans) {
    return plans.where((plan) {
      return (_selectedNetwork == null ||
              plan.network.toLowerCase() == _selectedNetwork!.toLowerCase()) &&
          (_bundleType == 'Data Bundles' ||
              (_bundleType == 'Broadband Router Bundles'
                  ? plan.category.toLowerCase().contains('broadband') ||
                      plan.name.toLowerCase().contains('router')
                  : true)) &&
          (_selectedCategory == null || plan.category == _selectedCategory) &&
          (!widget.redeemFreeData ||
              ((_planSizeMb(plan.name) ?? 0) > 0 &&
                  _planSizeMb(plan.name)! <= _allowanceMb));
    }).toList();
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _phoneFocus.dispose();
    _categoryScrollCtrl.dispose();
    super.dispose();
  }

  Widget _filterRow(List<String> categories) {
    final labels = ['All Plans', ...categories];
    return Container(
      height: 42,
      color: const Color(0xFF202020),
      child: Row(children: [
        Expanded(
          child: SingleChildScrollView(
            controller: _categoryScrollCtrl,
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              for (final label in labels)
                InkWell(
                  onTap: () => setState(() =>
                      _selectedCategory = label == 'All Plans' ? null : label),
                  child: Container(
                    height: 42,
                    constraints: const BoxConstraints(minWidth: 88),
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: (_selectedCategory ?? 'All Plans') == label
                              ? _yellow
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                    ),
                    child: Text(label,
                        maxLines: 1,
                        style: TextStyle(
                          color: (_selectedCategory ?? 'All Plans') == label
                              ? Colors.white
                              : Colors.white70,
                          fontSize: 14,
                          fontWeight:
                              (_selectedCategory ?? 'All Plans') == label
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                        )),
                  ),
                ),
            ]),
          ),
        ),
        InkWell(
          onTap: () {
            if (!_categoryScrollCtrl.hasClients) return;
            final next = (_categoryScrollCtrl.offset + 180)
                .clamp(0.0, _categoryScrollCtrl.position.maxScrollExtent);
            _categoryScrollCtrl.animateTo(next,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut);
          },
          child: const SizedBox(
            width: 38,
            height: 42,
            child: Icon(Icons.chevron_right, color: Colors.white, size: 22),
          ),
        ),
      ]),
    );
  }

  Widget _recipientInput() => Container(
        margin: const EdgeInsets.fromLTRB(16, 16, 16, 20),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF1D1D1D),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white10),
        ),
        child: Row(children: [
          InkWell(
            onTap: _pickNetwork,
            borderRadius: BorderRadius.circular(20),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              VtuNetworkLogo(
                network: VtuAgentService.byId(_selectedNetwork),
                size: 42,
                selected: true,
              ),
              const SizedBox(width: 3),
              const Icon(Icons.keyboard_arrow_down,
                  color: Colors.white70, size: 20),
            ]),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _phoneCtrl,
              focusNode: _phoneFocus,
              keyboardType: TextInputType.phone,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'Enter phone number',
                hintStyle: TextStyle(color: Colors.white38),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                // ── Subtle Gradient App Bar ──────────────────────────────────
                Container(
                  decoration: const BoxDecoration(
                      gradient: LinearGradient(
                          colors: [Color(0xFF303030), Color(0xFF111111)])),
                  padding: const EdgeInsets.fromLTRB(8, 16, 16, 22),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new,
                            color: Colors.white, size: 20),
                        onPressed: () => Get.back(),
                      ),
                      Expanded(
                        child: Text(
                          'Data Bundles',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      IconButton(
                          onPressed: () => _phoneFocus.requestFocus(),
                          icon: const Icon(Icons.search, color: Colors.white)),
                    ],
                  ),
                ),

                // ── Category tabs ───────────────────────────────────────────
                _recipientInput(),
                SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
                    child: Row(children: [
                      for (final label in [
                        'For You',
                        'Data Bundles',
                        'Broadband Router Bundles'
                      ])
                        Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: GestureDetector(
                              onTap: () => setState(() {
                                _bundleType = label;
                                _selectedCategory = null;
                              }),
                              child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 19, vertical: 9),
                                  decoration: BoxDecoration(
                                      color: label == _bundleType
                                          ? _yellow
                                          : const Color(0xFF1B1B1B),
                                      borderRadius: BorderRadius.circular(30),
                                      boxShadow: label == _bundleType
                                          ? [
                                              BoxShadow(
                                                  color: _yellow.withValues(
                                                      alpha: .25),
                                                  blurRadius: 12)
                                            ]
                                          : null),
                                  child: Text(label,
                                      style: TextStyle(
                                          color: label == _bundleType
                                              ? Colors.black
                                              : Colors.white54,
                                          fontWeight: FontWeight.w700))),
                            )),
                    ])),
                if (widget.redeemFreeData)
                  FutureBuilder<int>(
                    future: _allowanceFuture,
                    builder: (context, snapshot) {
                      _allowanceMb = snapshot.data ?? 0;
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 9),
                        child: Row(children: [
                          Expanded(
                              child: Text(
                                  snapshot.hasError
                                      ? 'Could not load your free data allowance'
                                      : '${_allowanceMb}MB free data available • Plans up to this size',
                                  style: const TextStyle(
                                      color: _yellow, fontSize: 12))),
                          if (_pendingRedemption != null)
                            TextButton(
                                onPressed: _checkRedemption,
                                child: const Text('Check status')),
                        ]),
                      );
                    },
                  ),
                FutureBuilder<List<VtuDataPlan>>(
                  future: _plansFuture,
                  builder: (context, snapshot) {
                    final categories = (snapshot.data ?? const <VtuDataPlan>[])
                        .where((plan) =>
                            _selectedNetwork == null ||
                            plan.network.toLowerCase() ==
                                _selectedNetwork!.toLowerCase())
                        .map((plan) => plan.category.trim())
                        .where((name) => name.isNotEmpty)
                        .toSet()
                        .toList()
                      ..sort();
                    return _filterRow(categories);
                  },
                ),

                // ── Bundles List ─────────────────────────────────────────────
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 96),
                    children: [
                      FutureBuilder<List<VtuDataPlan>>(
                        future: _plansFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState !=
                              ConnectionState.done) {
                            return const _BundleLoadingShimmer();
                          }
                          if (snapshot.hasError) {
                            return Center(
                                child: TextButton(
                              onPressed: _retryPlans,
                              child: const Text(
                                  'Could not load plans. Tap to retry.',
                                  style: TextStyle(color: _yellow)),
                            ));
                          }
                          final plans =
                              _visiblePlans(snapshot.data ?? const []);
                          if (plans.isEmpty) {
                            return const Padding(
                              padding: EdgeInsets.all(20),
                              child: Text(
                                  'No plans available in this category.',
                                  style: TextStyle(color: Colors.white70)),
                            );
                          }
                          return Column(
                              children: plans
                                  .map(
                                    (b) => Container(
                                      margin: const EdgeInsets.only(bottom: 16),
                                      padding: const EdgeInsets.fromLTRB(
                                          14, 17, 14, 15),
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Color(0xFF131E29),
                                            Color(0xFF17202A),
                                            Color(0xFF312420),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(17),
                                        border: Border.all(
                                          color: Colors.white
                                              .withValues(alpha: 0.08),
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black
                                                .withValues(alpha: 0.35),
                                            blurRadius: 18,
                                            spreadRadius: 1,
                                            offset: const Offset(0, 8),
                                          ),
                                          BoxShadow(
                                            color: const Color(0xFF8A9BAA)
                                                .withValues(alpha: 0.06),
                                            blurRadius: 14,
                                            spreadRadius: -2,
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(b.name,
                                              style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w700)),
                                          const SizedBox(height: 15),
                                          Row(children: [
                                            Expanded(
                                                child: _planMetric(
                                                    Icons.wifi,
                                                    'Data',
                                                    RegExp(r'\d+(?:\.\d+)?\s*(?:GB|MB|TB)',
                                                                caseSensitive:
                                                                    false)
                                                            .firstMatch(b.name)
                                                            ?.group(0) ??
                                                        b.name)),
                                            Container(
                                                height: 36,
                                                width: 1,
                                                color: _yellow.withValues(
                                                    alpha: 0.25)),
                                            Expanded(
                                                child: _planMetric(
                                                    Icons
                                                        .phone_in_talk_outlined,
                                                    'Voice',
                                                    'N/A')),
                                            Container(
                                                height: 36,
                                                width: 1,
                                                color: _yellow.withValues(
                                                    alpha: 0.25)),
                                            Expanded(
                                                child: _planMetric(
                                                    Icons.access_time_outlined,
                                                    'Validity',
                                                    b.validity.isEmpty
                                                        ? 'N/A'
                                                        : b.validity)),
                                          ]),
                                          const SizedBox(height: 18),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: GestureDetector(
                                                  onTap: widget.redeemFreeData
                                                      ? () => _redeem(b)
                                                      : () => Get.to(
                                                            () =>
                                                                MtnBundleMoreInfoScreen(
                                                              title: b.name,
                                                              network:
                                                                  b.network,
                                                              price:
                                                                  '₦${_price(b.price)}',
                                                              validity:
                                                                  b.validity,
                                                              rateLabel:
                                                                  'Data rate:',
                                                              description:
                                                                  '${b.network} ${b.name}',
                                                            ),
                                                            transition:
                                                                Transition
                                                                    .rightToLeft,
                                                          ),
                                                  child: Container(
                                                    height: 38,
                                                    decoration: BoxDecoration(
                                                      gradient:
                                                          const LinearGradient(
                                                        colors: [
                                                          Color(0xFF48484C),
                                                          Color(0xFF303035)
                                                        ],
                                                        begin:
                                                            Alignment.topCenter,
                                                        end: Alignment
                                                            .bottomCenter,
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              24),
                                                      border: Border.all(
                                                        color: Colors.white
                                                            .withValues(
                                                                alpha: 0.14),
                                                      ),
                                                    ),
                                                    child: const Center(
                                                      child: Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        children: const [
                                                          Text('More Info',
                                                              style: TextStyle(
                                                                  color: Colors
                                                                      .white,
                                                                  fontSize: 13,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w700)),
                                                          SizedBox(width: 7),
                                                          Icon(
                                                              Icons
                                                                  .info_outline,
                                                              color:
                                                                  Colors.white,
                                                              size: 17),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: GestureDetector(
                                                  onTap: () => Get.to(
                                                    () =>
                                                        MtnPaymentSummaryScreen(
                                                      title: b.name,
                                                      planId: b.id,
                                                      validity: b.validity,
                                                      price:
                                                          '₦${_price(b.price)}',
                                                      phone: _phoneCtrl.text
                                                          .trim(),
                                                    ),
                                                    transition:
                                                        Transition.rightToLeft,
                                                  ),
                                                  child: Container(
                                                    height: 38,
                                                    decoration: BoxDecoration(
                                                      gradient:
                                                          const LinearGradient(
                                                        colors: [
                                                          Color(0xFFFFDE48),
                                                          Color(0xFFFCD402)
                                                        ],
                                                        begin:
                                                            Alignment.topCenter,
                                                        end: Alignment
                                                            .bottomCenter,
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              24),
                                                      boxShadow: [
                                                        BoxShadow(
                                                            color: _yellow
                                                                .withValues(
                                                                    alpha: .25),
                                                            blurRadius: 12)
                                                      ],
                                                    ),
                                                    child: Center(
                                                      child: Text(
                                                        widget.redeemFreeData
                                                            ? 'Redeem ${_planSizeMb(b.name)}MB'
                                                            : 'Buy (₦${_price(b.price)})',
                                                        style: TextStyle(
                                                          color: Colors.black,
                                                          fontSize: 13.5,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                  .toList());
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// MTN Bundle More Info Screen (Receipt Card)
// ─────────────────────────────────────────────────────────────────────────────
class MtnBundleMoreInfoScreen extends StatelessWidget {
  const MtnBundleMoreInfoScreen({
    super.key,
    required this.title,
    required this.price,
    required this.validity,
    required this.rateLabel,
    required this.description,
    this.network = 'mtn',
  });

  final String title;
  final String price;
  final String validity;
  final String rateLabel;
  final String description;
  final String network;

  static const Color _yellow = Color(0xFFFCD402);

  String get displayValidity => VtuDataPlan.resolveValidity(title, validity);

  String get networkName => switch (network.toLowerCase()) {
        'mtn' => 'MTN',
        'glo' => 'GLO',
        'airtel' => 'Airtel',
        'etisalat' => 'T2',
        _ => network.toUpperCase(),
      };

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(children: [
          Container(height: height * .31, color: _yellow),
          SingleChildScrollView(
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(15, 16, 15, 10),
                child: Row(children: [
                  IconButton(
                    onPressed: Get.back,
                    icon: const Icon(Icons.arrow_back_ios_new,
                        color: Colors.black, size: 20),
                  ),
                  Expanded(
                    child: Text(title,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.black,
                            fontSize: 17,
                            fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(width: 42),
                ]),
              ),
              const SizedBox(height: 7),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: ClipPath(
                  clipper: _ScallopedReceiptClipper(),
                  child: Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(minHeight: 408),
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 67),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(26)),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          width: double.infinity,
                          height: 51,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF7F8FB),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border:
                                  Border.all(color: Colors.black, width: 1.3),
                            ),
                            child: Text(networkName,
                                style: const TextStyle(
                                    color: Colors.black,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900)),
                          ),
                        ),
                        const SizedBox(height: 8),
                        _infoRow('Price:', price),
                        _divider(),
                        _infoRow('Validity Period:', displayValidity),
                        _divider(),
                        _infoRow('Renewable:', 'No'),
                        _divider(),
                        _infoRow('Promotion Applicable:', 'No'),
                        _divider(),
                        InkWell(
                          onTap: () => Get.snackbar('Data rate',
                              'The network has not supplied a data rate for this plan.',
                              backgroundColor: const Color(0xFF202020),
                              colorText: Colors.white),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 17),
                            child: Row(children: [
                              Expanded(
                                child: Text(rateLabel,
                                    style: const TextStyle(
                                        color: Color(0xFF737584),
                                        fontSize: 13.5)),
                              ),
                              const Text('View',
                                  style: TextStyle(
                                      color: Colors.black, fontSize: 13.5)),
                              const SizedBox(width: 5),
                              const Icon(Icons.chevron_right,
                                  color: Colors.black, size: 18),
                            ]),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _infoRow(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(children: [
          Expanded(
            flex: 5,
            child: Text(label,
                style:
                    const TextStyle(color: Color(0xFF737584), fontSize: 13.5)),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 4,
            child: Text(value,
                textAlign: TextAlign.end,
                softWrap: true,
                style: const TextStyle(
                    color: Colors.black,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600)),
          ),
        ]),
      );

  Widget _divider() => const Divider(
        height: 1,
        thickness: 1,
        color: Color(0xFFE8E8EB),
      );
}

class _ScallopedReceiptClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const double toothWidth = 18.0;
    const double toothDepth = 7.0;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - toothDepth);

    final int count = (size.width / toothWidth).floor().clamp(1, 100);
    final double step = size.width / count;

    for (int i = count; i > 0; i--) {
      final double xStart = i * step;
      final double xEnd = (i - 1) * step;
      final double xMid = (xStart + xEnd) / 2;
      path.quadraticBezierTo(
        xMid,
        size.height + toothDepth * 0.4,
        xEnd,
        size.height - toothDepth,
      );
    }

    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
