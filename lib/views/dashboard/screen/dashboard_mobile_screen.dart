part of 'dashboard_screen.dart';

class DashboardMobileScreen extends StatefulWidget {
  const DashboardMobileScreen({super.key});

  @override
  State<DashboardMobileScreen> createState() => _DashboardMobileScreenState();
}

class _DashboardMobileScreenState extends State<DashboardMobileScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<MtnMarketplaceState> _marketplaceKey =
      GlobalKey<MtnMarketplaceState>();
  final ScrollController _homeScroll = ScrollController();

  Future<void> _openReferAndEarn() async {
    if (_marketplaceKey.currentState != null) {
      _marketplaceKey.currentState!.showReferAndEarn();
      return;
    }
    if (_homeScroll.hasClients) {
      await _homeScroll.animateTo(_homeScroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _marketplaceKey.currentState?.showReferAndEarn();
    });
  }

  @override
  void dispose() {
    _homeScroll.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) SupportPushService.requestNotificationPermission();
      if (mounted) DailyDataNotificationService.sync();
      BitelWalletCycleService.processPendingCycles();
      _maybePromptCompleteProfile();
    });
  }

  Future<void> _maybePromptCompleteProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || !mounted) return;
    try {
      final profile = await UserProfileService.getProfile(user);
      if (profile == null && mounted) {
        await showBitelCompleteProfileOverlay(context);
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Color(0xFF343238),
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: const Color(0xFF000000),
        drawer: const BitelReferenceDrawer(),
        drawerEnableOpenDragGesture: true,
        body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Column(
              children: [
                // Sticky Top Bar (Profile header + Coins banner)
                BitelHomeHeader(
                  onAvatarTap: () => _scaffoldKey.currentState?.openDrawer(),
                ),
                const BitelLiveActivityStrip(),
                // Scrollable Dashboard Content
                Expanded(
                  child: RefreshIndicator(
                    color: const Color(0xFFFCD402),
                    backgroundColor: const Color(0xFF1E1E1E),
                    onRefresh: () async {
                      final controller = Get.find<DashboardController>();
                      controller.getDashboardInfo();
                    },
                    child: ListView(
                      controller: _homeScroll,
                      padding: EdgeInsets.zero,
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        const BitelHomeBalancePanel(),
                        HomeReveal(
                          delay: Duration(milliseconds: 55),
                          child: MtnQuickActions(
                            onReferAndEarn: _openReferAndEarn,
                          ),
                        ),
                        HomeReveal(
                          delay: Duration(milliseconds: 125),
                          child: MtnMarketplace(key: _marketplaceKey),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        ),
      ),
    );
  }
}
