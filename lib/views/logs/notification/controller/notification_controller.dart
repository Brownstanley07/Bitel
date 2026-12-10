import 'package:get/get.dart';
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import '../../../../base/utils/basic_import.dart';
import '../../model/notification_model.dart';

class NotificationController extends GetxController {
  @override
  void onInit() {
    getNotificationInfo();
    super.onInit();
  }

  final _isLoading = false.obs;
  bool get isLoading => _isLoading.value;

  NotificationModel? _notificationModel;
  NotificationModel? get notificationModel => _notificationModel;

  Future<NotificationModel?> getNotificationInfo() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _isLoading.value = true;
      try {
        final token = await user.getIdToken();
        final response = await http.get(
          Uri.parse('${ApiConfig.baseUrl}/firebase/user/notifications'),
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token'
          },
        ).timeout(const Duration(seconds: 20));
        if (response.statusCode != 200) {
          CustomSnackBar.error('Notifications are temporarily unavailable.');
          return null;
        }
        _notificationModel = NotificationModel.fromJson(
            jsonDecode(response.body) as Map<String, dynamic>);
        return _notificationModel;
      } catch (_) {
        CustomSnackBar.error('Notifications are temporarily unavailable.');
        return null;
      } finally {
        _isLoading.value = false;
      }
    }
    return RequestProcess().request<NotificationModel>(
      fromJson: NotificationModel.fromJson,
      apiEndpoint: ApiEndpoint.notification,
      isLoading: _isLoading,
      onSuccess: (value) {
        _notificationModel = value!;
      },
    );
  }
}
