import 'dart:io';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../base/utils/basic_import.dart';
import '../../logs/model/transaction_history_model.dart';

class TransactionHistoryController extends GetxController {
  RxString expandedTransactionId = ''.obs;
  @override
  void onInit() {
    getTransactionHistory();
    super.onInit();
  }

  var selectedFilter = "".obs;
  RxList<Transaction> transactionsList = <Transaction>[].obs;
  List<Transaction> get visibleTransactions =>
      transactionsList.isNotEmpty ? transactionsList.toList() : <Transaction>[];
  RxList<String> transactionFilterList = <String>[].obs;

  final _isLoading = false.obs;
  bool get isLoading => _isLoading.value;

  late TransactionHistoryModel _transactionHistoryModel;
  TransactionHistoryModel get transactionHistoryModel =>
      _transactionHistoryModel;

  Future<TransactionHistoryModel?> getTransactionHistory() async {
    Map<String, String> queryParams = {"slug": selectedFilter.value};
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser != null) {
      _isLoading.value = true;
      try {
        final token = await firebaseUser.getIdToken();
        final url =
            Uri.parse('${ApiConfig.baseUrl}/firebase/user/transaction/log')
                .replace(queryParameters: queryParams);
        final response = await http.get(url, headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        }).timeout(const Duration(seconds: 20));
        if (response.statusCode != 200) {
          CustomSnackBar.error(response.statusCode == 403
              ? 'Your account is not linked to transaction history yet.'
              : 'Transaction history is unavailable. Please try again.');
          return null;
        }
        final model = TransactionHistoryModel.fromJson(
            jsonDecode(response.body) as Map<String, dynamic>);
        _transactionHistoryModel = model;
        transactionsList.assignAll(model.data.transactions);
        transactionFilterList.assignAll(model.data.transactionTypes);
        return model;
      } catch (_) {
        CustomSnackBar.error(
            'Transaction history is unavailable. Please try again.');
        return null;
      } finally {
        _isLoading.value = false;
      }
    }
    return RequestProcess().request<TransactionHistoryModel>(
      fromJson: TransactionHistoryModel.fromJson,
      apiEndpoint: ApiEndpoint.transactionLog,
      isLoading: _isLoading,
      queryParams: queryParams,
      onSuccess: (value) {
        _transactionHistoryModel = value!;
        transactionsList.clear();
        transactionFilterList.clear();
        transactionsList.addAll(_transactionHistoryModel.data.transactions);
        transactionFilterList
            .addAll(_transactionHistoryModel.data.transactionTypes);
      },
    );
  }

  Future<bool> requestPermissions() async {
    Map<Permission, PermissionStatus> status;
    if (Platform.isAndroid) {
      status = await [Permission.manageExternalStorage].request();
      debugPrint("Status $status");
    } else {
      status = await [Permission.storage].request();
    }
    var allAccept = true;
    status.forEach((permission, status) {
      if (status != PermissionStatus.granted) {
        allAccept = false;
      }
    });
    if (allAccept) {
      debugPrint("working fine");
      return true;
    }
    return false;
  }

  RxBool isDownloading = false.obs;
  RxString progress = "0%".obs;

  Future<void> downloadStatement(
      {required String url, required String fileName}) async {
    isDownloading.value = true;
    progress.value = "0%";
    try {
      final directory = await getExternalStorageDirectory();
      final filePath = "${directory?.path}/$fileName";
      Dio dio = Dio();
      await dio.download(
        url,
        filePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            progress.value =
                "${((received / total) * 100).toStringAsFixed(0)}%";
          }
        },
      );

      CustomSnackBar.success(
        message: "File downloaded to $filePath",
        title: Strings.success,
        onTap: (_) {
          OpenFile.open(filePath);
        },
      );

      isDownloading.value = false;
      progress.value = "Download Complete";
    } catch (e) {
      isDownloading.value = false;
      progress.value = "Error: $e";
      Get.snackbar("Error", "Failed to download file: $e",
          snackPosition: SnackPosition.TOP);
    }
  }
}
