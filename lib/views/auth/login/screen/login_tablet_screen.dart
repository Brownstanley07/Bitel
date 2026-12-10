part of 'login_screen.dart';

// Tablet uses the same Y'ello login UI (centered with max-width constraint)
class LogInTabletScreen extends StatelessWidget {
  const LogInTabletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0900),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: const LogInMobileScreen(),
        ),
      ),
    );
  }
}
