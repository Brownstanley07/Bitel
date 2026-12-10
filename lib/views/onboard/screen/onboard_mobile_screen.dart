part of 'onboard_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// MTN Onboarding Slides (Word-for-Word & Pixel-for-Pixel replica of Screenshots 1, 2, 3)
// ─────────────────────────────────────────────────────────────────────────────
class _SlideData {
  final String tabLabel;
  final String heading;
  final String subtitle;
  final String imageAsset;
  final List<Color> bgGradient;

  _SlideData({
    required this.tabLabel,
    required this.heading,
    required this.subtitle,
    required this.imageAsset,
    required this.bgGradient,
  });
}

final List<_SlideData> _kSlides = [
  _SlideData(
    tabLabel: 'Distribute & Earn',
    heading: 'DEPOSIT, DISTRIBUTE & EARN',
    subtitle:
        'BITEL Telecommunications provides affordable internet data services worldwide. Eligible distributors earn 2% daily profit on their deposits.',
    imageAsset: 'assets/bitel/onboard_invest.jpg',
    bgGradient: [
      const Color(0xFFE5B800),
      const Color(0xFFC79500),
      const Color(0xFF8B6B00),
    ],
  ),
  _SlideData(
    tabLabel: 'Free Data',
    heading: 'ENJOY FREE INTERNET DATA',
    subtitle:
        'Get free internet data bonuses on eligible deposits. Use the data yourself, share it with family and friends, or enjoy extra value.',
    imageAsset: 'assets/bitel/onboard_bonuses.jpg',
    bgGradient: [
      const Color(0xFFF5C518),
      const Color(0xFFD4A000),
      const Color(0xFF7A5C00),
    ],
  ),
  _SlideData(
    tabLabel: 'Buy Data',
    heading: 'BUY AFFORDABLE INTERNET DATA',
    subtitle:
        'Enjoy affordable data subscriptions across all major networks. Stay connected and save more.',
    imageAsset: 'assets/bitel/onboard_data.jpg',
    bgGradient: [
      const Color(0xFF2C2416),
      const Color(0xFFE5A812),
      const Color(0xFF5A4410),
    ],
  ),
  _SlideData(
    tabLabel: 'Buy Airtime',
    heading: 'BUY AIRTIME AT CHEAPER RATES',
    subtitle:
        'Top up airtime across all major networks at cheaper, discounted rates.',
    imageAsset: 'assets/bitel/onboard_airtime.jpg',
    bgGradient: [
      const Color(0xFFE5B800),
      const Color(0xFFB88600),
      const Color(0xFF4A3600),
    ],
  ),
];

class OnboardMobileScreen extends StatefulWidget {
  const OnboardMobileScreen({super.key});

  @override
  State<OnboardMobileScreen> createState() => _OnboardMobileScreenState();
}

class _OnboardMobileScreenState extends State<OnboardMobileScreen>
    with SingleTickerProviderStateMixin {
  static const Color _yellow = Color(0xFFFCD402);
  static const Color _darkBg = Color(0xFF0D0A00);
  static const Color _white = Colors.white;

  late final PageController _pageCtrl;
  late final AnimationController _progressCtrl;

  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageCtrl = PageController();
    _progressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          _goToPage((_currentPage + 1) % _kSlides.length);
        }
      });
    _progressCtrl.forward(from: 0);
  }

  void _scheduleNextSlide() {
    _progressCtrl.forward(from: 0);
  }

  @override
  void dispose() {
    _progressCtrl.dispose();
    _pageCtrl.dispose();
    super.dispose();
  }

  void _goToPage(int page) {
    if (page >= _kSlides.length) {
      _finish();
      return;
    }
    _pageCtrl.animateToPage(
      page,
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutExpo,
    );
  }

  void _finish() {
    _progressCtrl.stop();
    LocalStorage.save(onboardSave: true);
    Get.offAllNamed(
      Routes.loginScreen,
      arguments: {'transition': 'fade'},
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: _darkBg,
      body: Stack(
        children: [
          // ── Full-screen PageView with Rich Visual Backdrops ─────────────
          PageView.builder(
            controller: _pageCtrl,
            physics: const BouncingScrollPhysics(),
            itemCount: _kSlides.length,
            onPageChanged: (i) {
              setState(() => _currentPage = i);
              _scheduleNextSlide();
            },
            itemBuilder: (ctx, i) => AnimatedBuilder(
              animation: _pageCtrl,
              builder: (context, child) {
                final page =
                    _pageCtrl.hasClients && _pageCtrl.position.haveDimensions
                        ? (_pageCtrl.page ?? _currentPage.toDouble())
                        : _currentPage.toDouble();
                final distance = (page - i).abs().clamp(0.0, 1.0);
                return Transform.translate(
                  offset: Offset((page - i) * size.width * .08, 0),
                  child: Transform.scale(
                    scale: 1.0 + distance * .035,
                    child: Opacity(
                      opacity: 1.0 - distance * .12,
                      child: child,
                    ),
                  ),
                );
              },
              child: _buildSlideHero(ctx, i, size),
            ),
          ),

          // ── Bottom Content Panel (Tabs, Text & Button) ──────────────────
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildBottomPanel(size),
          ),
        ],
      ),
    );
  }

  // ── High-Fidelity Full-Bleed Human Portrait Hero ──────────────────────────
  Widget _buildSlideHero(BuildContext ctx, int i, Size size) {
    final slide = _kSlides[i];
    return SizedBox(
      width: size.width,
      height: size.height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            slide.imageAsset,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            errorBuilder: (_, __, ___) => Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    slide.bgGradient[0],
                    slide.bgGradient[1],
                    slide.bgGradient[2],
                    Colors.black,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Bottom Content Panel ──────────────────────────────────────────────────
  Widget _buildBottomPanel(Size size) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.black.withValues(alpha: 0.7),
            Colors.black.withValues(alpha: 0.95),
            Colors.black,
          ],
          stops: const [0.0, 0.35, 0.7, 1.0],
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        24,
        36,
        24,
        MediaQuery.of(context).padding.bottom + 26,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tab Row: Deals  ●  Free  ●  Manage
          _buildTabRow(),

          const SizedBox(height: 12),

          // Animated filler progress bar carousel
          AnimatedBuilder(
            animation: _progressCtrl,
            builder: (context, _) => Row(
              children: List.generate(_kSlides.length, (i) {
                final double fill = i < _currentPage
                    ? 1.0
                    : i == _currentPage
                        ? _progressCtrl.value
                        : 0.0;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                        right: i < _kSlides.length - 1 ? 6 : 0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: Container(
                        height: 4,
                        width: double.infinity,
                        color: _white.withValues(alpha: 0.25),
                        alignment: Alignment.centerLeft,
                        child: SizedBox(
                          width: double.infinity,
                          height: 4,
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: fill.clamp(0.0, 1.0),
                            child: Container(
                              height: 4,
                              decoration: BoxDecoration(
                                color: _yellow,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),

          const SizedBox(height: 16),

          // Heading + Subtitle Text
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, .1),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: ConstrainedBox(
              key: ValueKey(_currentPage),
              constraints: const BoxConstraints(minHeight: 88),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _kSlides[_currentPage].heading,
                    style: const TextStyle(
                      color: _yellow,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _kSlides[_currentPage].subtitle,
                    style: const TextStyle(
                      color: _white,
                      fontSize: 14.5,
                      height: 1.45,
                      fontWeight: FontWeight.w400,
                      letterSpacing: -0.2,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // CTA Button: Let's get started
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _finish,
              style: ElevatedButton.styleFrom(
                backgroundColor: _yellow,
                foregroundColor: Colors.black,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              child: const Text(
                "Let's get started",
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: Colors.black,
                  letterSpacing: -0.2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Tab row (Invest & Earn ● Free Data ● Buy Data ● Buy Airtime) ──────────
  Widget _buildTabRow() {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        children: List.generate(_kSlides.length, (i) {
          return Row(
            children: [
              _tabItem(_kSlides[i].tabLabel, i),
              if (i < _kSlides.length - 1) _yellowDot(),
            ],
          );
        }),
      ),
    );
  }

  Widget _tabItem(String text, int index) {
    final bool isSelected = _currentPage == index;
    return GestureDetector(
      onTap: () => _goToPage(index),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(
          text,
          style: TextStyle(
            color: isSelected ? _white : _white.withValues(alpha: 0.65),
            fontSize: 16,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _yellowDot() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        width: 6,
        height: 6,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: _yellow,
        ),
      ),
    );
  }
}
