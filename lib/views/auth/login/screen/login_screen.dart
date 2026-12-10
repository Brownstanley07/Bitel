import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../routes/routes.dart';
import '../../../../base/utils/basic_import.dart';
import '../../../../base/api/services/firebase_auth_service.dart';
import '../../../../base/api/services/user_profile_service.dart';
import '../../../../base/utils/local_storage.dart';
import '../../../../base/utils/notification_store.dart';
import '../../../dashboard/screen/mtn_drawer_pages.dart';
part 'login_mobile_screen.dart';
part 'login_tablet_screen.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobile: const LogInMobileScreen(),
      tablet: LogInTabletScreen(),
    );
  }
}
