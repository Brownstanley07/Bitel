import 'package:dio/dio.dart';

import '../endpoint/api_endpoint.dart';

class VtuDataPlan {
  const VtuDataPlan(
      {required this.id,
      required this.network,
      required this.name,
      required this.price,
      required this.validity,
      required this.category});

  final String id;
  final String network;
  final String name;
  final String price;
  final String validity;
  final String category;

  static String resolveValidity(String name, Object? rawValidity) {
    final supplied = rawValidity?.toString().trim() ?? '';
    if (supplied.isNotEmpty && supplied.toLowerCase() != 'null') {
      return supplied;
    }
    final duration = RegExp(
      r'\b(\d+)\s*[- ]?\s*(day|week|month|hour)s?\b',
      caseSensitive: false,
    ).firstMatch(name);
    if (duration != null) {
      final count = int.parse(duration.group(1)!);
      final unit = duration.group(2)!.toLowerCase();
      return '$count ${unit[0].toUpperCase()}${unit.substring(1)}${count == 1 ? '' : 's'}';
    }
    final period = RegExp(r'\b(daily|weekly|monthly)\b', caseSensitive: false)
        .firstMatch(name);
    if (period != null) {
      final value = period.group(1)!.toLowerCase();
      return '${value[0].toUpperCase()}${value.substring(1)}';
    }
    return 'Not specified';
  }

  factory VtuDataPlan.fromJson(Map<String, dynamic> json) => VtuDataPlan(
        id: json['plan_id'].toString(),
        network: json['network'].toString(),
        name: json['name'].toString(),
        // Bitel is a pass-through service: display and charge the provider
        // cost. The backend may expose it as `provider_cost`/`cost`; older
        // responses only expose `price`, which is already normalized to cost.
        price:
            (json['provider_cost'] ?? json['cost'] ?? json['price']).toString(),
        validity: resolveValidity(
          json['name']?.toString() ?? '',
          json['validity'],
        ),
        category: json['category'].toString(),
      );
}

class VtuNetwork {
  const VtuNetwork({
    required this.id,
    required this.name,
    required this.colorValue,
    required this.logoAsset,
  });

  final String id;
  final String name;
  final int colorValue;
  final String logoAsset;
}

class VtuAgentService {
  VtuAgentService._();

  static const String apiBaseUrl = 'https://api.vtuagent.com/v1';

  static Future<List<VtuDataPlan>> fetchDataPlans() async {
    final response = await Dio(BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 12),
    )).get<Map<String, dynamic>>('${ApiConfig.baseUrl}/vtuagent/data/plans');
    final raw = response.data?['data'];
    if (raw is! List) throw const FormatException('Invalid data plan response');
    return raw
        .whereType<Map<String, dynamic>>()
        .map(VtuDataPlan.fromJson)
        .toList();
  }

  /// Network identifiers accepted by VTUAgent's airtime endpoint. The API key
  /// and wallet-funded purchase calls must be handled by the Bitel backend.
  static const List<VtuNetwork> supportedNetworks = [
    VtuNetwork(
      id: 'mtn',
      name: 'MTN',
      colorValue: 0xFFFFCB05,
      logoAsset: 'assets/icons/networks/mtn.png',
    ),
    VtuNetwork(
      id: 'airtel',
      name: 'Airtel',
      colorValue: 0xFFED1C24,
      logoAsset: 'assets/icons/networks/airtel.png',
    ),
    VtuNetwork(
      id: 'glo',
      name: 'Glo',
      colorValue: 0xFF50B848,
      logoAsset: 'assets/icons/networks/glo.png',
    ),
    // VTUAgent still expects the legacy `etisalat` service identifier even
    // though the consumer brand changed from 9mobile to T2 in August 2025.
    VtuNetwork(
      id: 'etisalat',
      name: 'T2',
      colorValue: 0xFFFF5C05,
      logoAsset: 'assets/icons/networks/t2.png',
    ),
  ];

  static VtuNetwork byId(String? id) => supportedNetworks.firstWhere(
        (network) => network.id == id,
        orElse: () => supportedNetworks.first,
      );
}
