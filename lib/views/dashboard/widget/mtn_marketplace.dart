import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../base/api/services/bank_directory_service.dart';
import '../../../../base/api/services/vtuagent_service.dart';
import '../../../../base/api/services/free_data_bonus_service.dart';
import '../../../../base/widgets/vtu_network_logo.dart';
import '../../../../routes/routes.dart';
import '../../subscription/screen/mtn_services_screens.dart';
import '../screen/bitel_account_summary_screen.dart';
import 'home_skeleton.dart';

// ─────────────────────────────────────────────────────────────────────────────
// MTN Marketplace Grid & Foundation Banner
// ─────────────────────────────────────────────────────────────────────────────
class MtnMarketplace extends StatefulWidget {
  const MtnMarketplace({super.key});

  @override
  State<MtnMarketplace> createState() => MtnMarketplaceState();
}

class MtnMarketplaceState extends State<MtnMarketplace> {
  int _selectedTab = 0;
  int _foundationPage = 0;
  final PageController _foundationCtrl = PageController(viewportFraction: 0.92);
  final GlobalKey _quickServicesKey = GlobalKey();
  final List<String> _tabs = [
    'Buy Airtime',
    'Redeem Free Data',
    'Buy Data',
    'Refer & Earn',
  ];
  Future<List<NigerianBank>>? _banksFuture;

  @override
  void dispose() {
    _foundationCtrl.dispose();
    super.dispose();
  }

  Future<List<NigerianBank>> get _bankLoad =>
      _banksFuture ??= BankDirectoryService.fetchNigerianBanks();

  static final List<_ServiceItem> _networkProviders =
      VtuAgentService.supportedNetworks
          .map(
            (network) => _ServiceItem(
              label: network.name,
              serviceCode: network.id,
              child: VtuNetworkLogo(network: network, size: 40),
            ),
          )
          .toList(growable: false);

  // ignore: unused_field
  static final List<_ServiceItem> _hotServices = [
    _hot('BetKing Join & Get N100', 'K', const Color(0xFF12306B)),
    _hot('SportyTV', 'S TV', const Color(0xFFF14165)),
    _hot('AidaCredit', 'A', const Color(0xFF3866EA)),
    _hot('MSport', 'M', const Color(0xFFFFCB31)),
    _hot('1XBet', '1X', const Color(0xFF176BA8)),
    _hot('OKash Fast Loans & Cash', 'OK', const Color(0xFF29B669)),
    _hot('Coronation', 'C', const Color(0xFFFFFFFF)),
    _hot('Invest with BluNest', 'B', const Color(0xFF345D9B)),
    _hot('WhoDeyCall', 'W', const Color(0xFF111111)),
    _hot('Lucky Number', 'LN', const Color(0xFF262626)),
    _hot('Cowrywise Save & Invest', 'C', const Color(0xFF1377E7)),
    _hot('Apple Music', '♫', const Color(0xFFF34668)),
  ];

  static _ServiceItem _hot(String label, String mark, Color color) =>
      _ServiceItem(
        label: label,
        child: CircleAvatar(
          backgroundColor: color,
          child: Text(mark,
              style: TextStyle(
                  color: color == Colors.white ? Colors.black : Colors.white,
                  fontSize: mark.length > 1 ? 11 : 19,
                  fontWeight: FontWeight.w900)),
        ),
      );

  List<_ServiceItem> get _activeServices {
    switch (_selectedTab) {
      case 0:
        return _networkProviders;
      case 1:
        return _networkProviders;
      case 2:
        return _networkProviders;
      default:
        return _networkProviders;
    }
  }

  void _onServiceTap({NigerianBank? bank, _ServiceItem? service}) {
    switch (_selectedTab) {
      case 0:
        Get.toNamed(Routes.airtimeScreen,
            arguments: {'network': service?.serviceCode});
        break;
      case 1:
        _openFreeData(network: service?.serviceCode);
        break;
      case 2:
        Get.toNamed(Routes.dataScreen,
            arguments: {'network': service?.serviceCode});
        break;
      case 3:
        Get.to(() => const BitelAccountSummaryScreen(initialTab: 3));
        break;
    }
  }

  Future<void> _openFreeData({String? network}) async {
    if (network == null) {
      _showQuickService(1);
      return;
    }
    try {
      final remaining = await FreeDataBonusService.remainingMegabytes();
      if (remaining <= 0) {
        await FreeDataBonusService.notifyNotEligible();
        return;
      }
      if (!mounted) return;
      Get.to(() => const MtnDataScreen(redeemFreeData: true),
          arguments: {'network': network});
    } catch (error) {
      Get.snackbar(
          'Free data bonus', error.toString().replaceFirst('Bad state: ', ''));
    }
  }

  void _openQuickService(int index) {
    if (index == 1) {
      _openFreeData();
      return;
    }
    _showQuickService(index);
  }

  void _showQuickService(int index) {
    setState(() => _selectedTab = index);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _quickServicesKey.currentContext;
      if (target != null) {
        Scrollable.ensureVisible(target,
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOutCubic,
            alignment: .08);
      }
    });
  }

  void showReferAndEarn() => _showQuickService(3);

  Widget _buildReferralCode() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
      decoration: BoxDecoration(
        color: const Color(0xFF252525),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.people_outline_rounded,
              color: Color(0xFFFCD402), size: 28),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Refer & Earn',
                    style: TextStyle(color: Colors.white70, fontSize: 11)),
                SizedBox(height: 2),
                Text('View your referrals',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          IconButton(
            tooltip: 'View referral history',
            onPressed: () =>
                Get.to(() => const BitelAccountSummaryScreen(initialTab: 3)),
            icon: const Icon(Icons.chevron_right,
                color: Color(0xFFFCD402), size: 20),
          ),
        ],
      ),
    );
  }

  // ignore: unused_element
  Widget _buildBankGrid() {
    return FutureBuilder<List<NigerianBank>>(
      future: _bankLoad,
      builder: (context, snapshot) {
        final banks = snapshot.data?.take(12).toList(growable: false);
        if (banks == null) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(
              child: CircularProgressIndicator(
                color: Color(0xFFFCD402),
                strokeWidth: 2.5,
              ),
            ),
          );
        }
        return GridView.builder(
          itemCount: banks.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 10,
            crossAxisSpacing: 12,
            childAspectRatio: 0.78,
          ),
          itemBuilder: (context, index) {
            final bank = banks[index];
            return GestureDetector(
              onTap: () => _onServiceTap(bank: bank),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.25),
                      ),
                    ),
                    child: ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: bank.logoUrl,
                        fit: BoxFit.contain,
                        fadeInDuration: const Duration(milliseconds: 150),
                        placeholder: (_, __) => const Icon(
                          Icons.account_balance_rounded,
                          color: Color(0xFF555555),
                          size: 25,
                        ),
                        errorWidget: (_, __, ___) => const Icon(
                          Icons.account_balance_rounded,
                          color: Color(0xFF555555),
                          size: 25,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    bank.name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      height: 1.15,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildServiceGrid() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
      decoration: BoxDecoration(
        color: const Color(0xFF252525),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: _activeServices.map((item) {
          return Expanded(
            child: GestureDetector(
              onTap: () => _onServiceTap(service: item),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(width: 40, height: 40, child: item.child),
                  const SizedBox(height: 3),
                  Text(
                    item.label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      height: 1.15,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Quick Services Header ─────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  height: 1,
                  color: Colors.white.withValues(alpha: 0.15),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 14),
                child: Text(
                  'Quick Services',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  height: 1,
                  color: Colors.white.withValues(alpha: 0.15),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // ── Tabs: Deposit | Withdraw | Buy Airtime | Buy Data ───────────────
        Container(
          key: _quickServicesKey,
          color: const Color(0xFF353539),
          padding: const EdgeInsets.fromLTRB(18, 5, 18, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(_tabs.length, (i) {
              final isSelected = _selectedTab == i;
              return GestureDetector(
                onTap: () => _openQuickService(i),
                child: Column(
                  children: [
                    Text(
                      _tabs[i],
                      style: TextStyle(
                        color: isSelected
                            ? const Color(0xFFFCD402)
                            : Colors.white.withValues(alpha: 0.55),
                        fontSize: 13.5,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 2.5,
                      width: isSelected ? 48 : 0,
                      color: const Color(0xFFFCD402),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),

        const SizedBox(height: 8),

        // ── 4x3 Grid of 12 Services ───────────────────────────────────────
        Container(
          width: double.infinity,
          color: const Color(0xFF1D1D1D),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: _selectedTab == 3 ? _buildReferralCode() : _buildServiceGrid(),
        ),

        const SizedBox(height: 22),

        // ── Premium MTN Foundation / Bitel Highlights Carousel ──────────────
        _buildFoundationCarousel(),

        const SizedBox(height: 100), // padding for curved bottom nav bar
      ],
    );
  }

  Widget _buildFoundationCarousel() {
    final slides = [
      (
        tag: 'Distribute & Earn',
        title: 'DEPOSIT, DISTRIBUTE & EARN',
        subtitle:
            'Deposit and earn 2% daily bonus through our Internet data distribution business.',
        image: 'assets/bitel/onboard_invest.jpg',
        icon: Icons.auto_graph_rounded,
        onTap: () => Get.toNamed(Routes.subscriptionScreen),
      ),
      (
        tag: 'Free Data',
        title: 'ENJOY FREE DATA BONUSES',
        subtitle:
            'Receive free Internet data bonuses on every deposit. Redeem or share with loved ones.',
        image: 'assets/bitel/onboard_bonuses.jpg',
        icon: Icons.card_giftcard_rounded,
        onTap: () => _openFreeData(),
      ),
      (
        tag: 'Buy Data',
        title: 'BUY AFFORDABLE DATA',
        subtitle:
            'Enjoy affordable Internet data subscriptions across all major networks at cheaper rates.',
        image: 'assets/bitel/onboard_data.jpg',
        icon: Icons.wifi_rounded,
        onTap: () => _openQuickService(2),
      ),
      (
        tag: 'Buy Airtime',
        title: 'BUY AIRTIME AT CHEAPER RATES',
        subtitle:
            'Top up airtime across all major networks at cheaper, discounted rates.',
        image: 'assets/bitel/onboard_airtime.jpg',
        icon: Icons.smartphone_rounded,
        onTap: () => _openQuickService(0),
      ),
    ];

    return Column(
      children: [
        SizedBox(
          height: 110,
          child: PageView.builder(
            controller: _foundationCtrl,
            itemCount: slides.length,
            onPageChanged: (i) => setState(() => _foundationPage = i),
            itemBuilder: (context, index) {
              final s = slides[index];
              return GestureDetector(
                onTap: s.onTap,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFFFD525),
                        Color(0xFFF6C600),
                        Color(0xFFD8AB00),
                      ],
                    ),
                    border: Border.all(
                      color: const Color(0xFFFFE26A).withValues(alpha: 0.7),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(17),
                    child: Stack(
                      children: [
                        // Subtle right-side ambient glow
                        Positioned(
                          right: -18,
                          top: -18,
                          child: Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFFFCD402)
                                  .withValues(alpha: 0.08),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 65,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      s.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.black,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      s.subtitle,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.black87,
                                        fontSize: 11.2,
                                        height: 1.3,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              // Framed Real User Portrait Image
                              Expanded(
                                flex: 35,
                                child: Container(
                                  height: double.infinity,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: const Color(0xFFFCD402)
                                          .withValues(alpha: 0.45),
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFFFCD402)
                                            .withValues(alpha: 0.14),
                                        blurRadius: 10,
                                      ),
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12.5),
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        Image.asset(
                                          s.image,
                                          fit: BoxFit.cover,
                                          alignment: Alignment.topCenter,
                                          frameBuilder: (context, child, frame,
                                              wasSynchronouslyLoaded) {
                                            if (wasSynchronouslyLoaded)
                                              return child;
                                            return AnimatedSwitcher(
                                              duration: MediaQuery.maybeOf(
                                                              context)
                                                          ?.disableAnimations ==
                                                      true
                                                  ? Duration.zero
                                                  : const Duration(
                                                      milliseconds: 260),
                                              child: frame == null
                                                  ? const HomeSkeleton(
                                                      key: ValueKey(
                                                          'portrait-loading'),
                                                      width: double.infinity,
                                                      height: double.infinity,
                                                      radius: 12)
                                                  : KeyedSubtree(
                                                      key: const ValueKey(
                                                          'portrait-ready'),
                                                      child: child),
                                            );
                                          },
                                        ),
                                        Positioned(
                                          right: 6,
                                          bottom: 6,
                                          child: Container(
                                            width: 24,
                                            height: 24,
                                            decoration: const BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: Color(0xFFFCD402),
                                            ),
                                            child: Icon(
                                              s.icon,
                                              color: Colors.black,
                                              size: 13.5,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(slides.length, (i) {
            final isSelected = _foundationPage == i;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Container(
                width: isSelected ? 16 : 6,
                height: 6,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: isSelected
                      ? const Color(0xFFFCD402)
                      : const Color(0xFF3A3A3A),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _ServiceItem {
  final String label;
  final Widget child;
  final String? serviceCode;

  _ServiceItem({
    required this.label,
    required this.child,
    this.serviceCode,
  });
}
