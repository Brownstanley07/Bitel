import 'dart:async';

import 'package:flutter/material.dart';
import 'views/dashboard/screen/mtn_drawer_pages.dart' show MtnFloatingZigiBadge;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:ibanking/base/api/services/basic_services.dart';

import 'base/maintenance/maintenance_dialog.dart';
import 'base/utils/basic_import.dart';
import 'initializer.dart';
import 'firebase_options.dart';
import 'base/utils/local_storage.dart';
import 'routes/routes.dart';
import 'base/api/services/support_push_service.dart';
import 'base/api/services/daily_data_notification_service.dart';

void main() async {
  await AppInitializer.init();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  final auth = FirebaseAuth.instance;
  // The first auth event fires after Firebase restores its persisted session.
  final cachedUser = await auth.authStateChanges().first;
  if (cachedUser == null) {
    if (LocalStorage.isLoggedIn) await LocalStorage.clear();
  } else {
    try {
      await cachedUser.reload();
    } on FirebaseAuthException catch (error) {
      if (error.code == 'user-not-found' || error.code == 'user-disabled') {
        await auth.signOut();
        await LocalStorage.clear();
      }
    }
  }
  runApp(const MyApp());
  DailyDataNotificationService.watchSignOut();
  unawaited(SupportPushService.initialize());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final ValueNotifier<String> _currentRoute = ValueNotifier<String>(
    FirebaseAuth.instance.currentUser == null
        ? Routes.onboardScreen
        : Routes.navigation,
  );

  @override
  void dispose() {
    _currentRoute.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      minTextAdapt: true,
      splitScreenMode: true,
      ensureScreenSize: true,
      designSize: const Size(375, 812),
      builder: (_, child) => GetMaterialApp(
        debugShowCheckedModeBanner: false,
        initialRoute: FirebaseAuth.instance.currentUser == null
            ? Routes.onboardScreen
            : Routes.navigation,
        routingCallback: (routing) {
          if (routing?.current != null) {
            _currentRoute.value = routing!.current;
          }
        },
        title: Strings.appName,
        theme: Themes.light,
        darkTheme: Themes.dark,
        getPages: Routes.list,
        themeMode: ThemeMode.dark,
        initialBinding: BindingsBuilder(
          () async {
            Get.put(SystemMaintenanceController());
            // Language data is optional. The UI uses bundled labels when the
            // development API is unavailable, so do not initialize the remote
            // language controller during startup.
            unawaited(() async {
              try {
                await BasicServices.getBasicSettingsInfo();
              } catch (_) {
                // Remote branding is optional; BrandLogo provides a local fallback.
              }
            }());
          },
        ),
        builder: (context, widget) {
          ScreenUtil.init(context);
          return MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(1.0)),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Stack(
                children: [
                  widget!,
                  ValueListenableBuilder<String>(
                    valueListenable: _currentRoute,
                    builder: (_, route, __) {
                      const hiddenRoutes = <String>{
                        Routes.onboardScreen,
                        Routes.loginScreen,
                        Routes.emailLinkSentScreen,
                        Routes.completeProfileScreen,
                        Routes.otpVerificationScreen,
                        Routes.resetPasswordScreen,
                        Routes.setPasscodeScreen,
                        Routes.registrationScreen,
                        Routes.registrationEmailVerifyScreen,
                        Routes.forgotPasswordScreen,
                        Routes.kycInformationScreen,
                        Routes.twoFaVerificationScreenScreen,
                        Routes.moneyOutScreen,
                        Routes.tawkChatScreen,
                      };
                      if (FirebaseAuth.instance.currentUser == null ||
                          hiddenRoutes.contains(route) ||
                          route.contains('Splash') ||
                          route.contains('BitelBankWithdrawScreen')) {
                        return const SizedBox.shrink();
                      }
                      return const Positioned(
                        bottom: MtnFloatingZigiBadge.homeBottom,
                        right: MtnFloatingZigiBadge.homeRight,
                        child: MtnFloatingZigiBadge(),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
