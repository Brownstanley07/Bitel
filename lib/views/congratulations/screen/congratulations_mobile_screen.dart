part of 'congratulations_screen.dart';

class CongratulationsMobileScreen extends StatelessWidget {
  CongratulationsMobileScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: _bodyWidget(context),
      );

  _bodyWidget(BuildContext context) => SafeArea(
        child: PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            Get.offAllNamed(Routes.navigation);
          },
          child: Column(
            mainAxisAlignment: mainCenter,
            children: [
              CongratulationsMain(),
              CongratulationsButton(),
            ],
          ),
        ),
      );
}
