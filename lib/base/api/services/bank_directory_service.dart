import 'package:dio/dio.dart';

class NigerianBank {
  const NigerianBank({
    required this.name,
    required this.code,
    required this.domain,
  });

  final String name;
  final String code;
  final String domain;

  String get logoUrl =>
      'https://www.google.com/s2/favicons?domain=$domain&sz=128';
}

class BankDirectoryService {
  BankDirectoryService._();

  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.paystack.co',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  static const List<NigerianBank> _preferredBanks = [
    NigerianBank(name: 'OPay', code: '999992', domain: 'opayweb.com'),
    NigerianBank(name: 'PalmPay', code: '999991', domain: 'palmpay.com'),
    NigerianBank(name: 'Kuda Bank', code: '50211', domain: 'kuda.com'),
    NigerianBank(name: 'Moniepoint', code: '50515', domain: 'moniepoint.com'),
    NigerianBank(name: 'Access Bank', code: '044', domain: 'accessbankplc.com'),
    NigerianBank(name: 'GTBank', code: '058', domain: 'gtbank.com'),
    NigerianBank(name: 'Zenith Bank', code: '057', domain: 'zenithbank.com'),
    NigerianBank(name: 'UBA', code: '033', domain: 'ubagroup.com'),
    NigerianBank(
        name: 'First Bank', code: '011', domain: 'firstbanknigeria.com'),
    NigerianBank(name: 'Fidelity Bank', code: '070', domain: 'fidelitybank.ng'),
    NigerianBank(name: 'FCMB', code: '214', domain: 'fcmb.com'),
    NigerianBank(name: 'Wema Bank', code: '035', domain: 'wemabank.com'),
    NigerianBank(
        name: 'Stanbic IBTC', code: '221', domain: 'stanbicibtcbank.com'),
    NigerianBank(name: 'Sterling Bank', code: '232', domain: 'sterling.ng'),
    NigerianBank(name: 'Union Bank', code: '032', domain: 'unionbankng.com'),
    NigerianBank(name: 'Ecobank', code: '050', domain: 'ecobank.com'),
    NigerianBank(
        name: 'Polaris Bank', code: '076', domain: 'polarisbanklimited.com'),
    NigerianBank(
        name: 'Providus Bank', code: '101', domain: 'providusbank.com'),
    NigerianBank(name: 'Jaiz Bank', code: '301', domain: 'jaizbankplc.com'),
    NigerianBank(
        name: 'Keystone Bank', code: '082', domain: 'keystonebankng.com'),
    NigerianBank(name: 'Standard Chartered', code: '068', domain: 'sc.com'),
    NigerianBank(name: 'Citibank Nigeria', code: '023', domain: 'citibank.com'),
    NigerianBank(name: 'Globus Bank', code: '00103', domain: 'globusbank.com'),
    NigerianBank(name: 'SunTrust Bank', code: '100', domain: 'suntrustng.com'),
    NigerianBank(name: 'Optimus Bank', code: '107', domain: 'optimusbank.com'),
  ];

  static Future<List<NigerianBank>> fetchNigerianBanks() async {
    try {
      final responses = await Future.wait(
        List.generate(
          3,
          (index) => _dio.get<Map<String, dynamic>>(
            '/bank',
            queryParameters: {
              'country': 'nigeria',
              'currency': 'NGN',
              'type': 'nuban',
              'perPage': 100,
              'page': index + 1,
            },
          ),
        ),
      );
      final liveCodes = <String, NigerianBank>{};
      for (final response in responses) {
        final rows = response.data?['data'] as List<dynamic>? ?? const [];
        for (final row in rows.whereType<Map<String, dynamic>>()) {
          if (row['active'] == false) continue;
          final name = row['name']?.toString();
          final code = row['code']?.toString();
          if (name != null && code != null) {
            liveCodes[_key(name)] =
                NigerianBank(name: name, code: code, domain: 'paystack.com');
          }
        }
      }
      final preferred = _preferredBanks
          .where((bank) => _findLiveCode(bank, liveCodes) != null)
          .map((bank) => NigerianBank(
              name: bank.name,
              code: _findLiveCode(bank, liveCodes)!,
              domain: bank.domain));
      final all = <String, NigerianBank>{
        for (final bank in liveCodes.values) bank.code: bank
      };
      for (final bank in preferred) {
        all[bank.code] = bank;
      }
      return all.values.toList()..sort((a, b) => a.name.compareTo(b.name));
    } catch (_) {
      throw StateError('Bank list is unavailable. Please retry.');
    }
  }

  static String? _findLiveCode(
    NigerianBank bank,
    Map<String, NigerianBank> liveCodes,
  ) {
    final aliases = <String, List<String>>{
      'OPay': ['OPay Digital Services Limited (OPay)'],
      'Moniepoint': ['Moniepoint MFB'],
      'GTBank': ['Guaranty Trust Bank'],
      'UBA': ['United Bank For Africa'],
      'First Bank': ['First Bank of Nigeria'],
      'FCMB': ['First City Monument Bank'],
      'Stanbic IBTC': ['Stanbic IBTC Bank'],
      'Union Bank': ['Union Bank of Nigeria'],
      'Ecobank': ['Ecobank Nigeria'],
      'Standard Chartered': ['Standard Chartered Bank'],
      'SunTrust Bank': ['Suntrust Bank'],
      'Optimus Bank': ['Optimus Bank Limited'],
    };
    for (final candidate in [bank.name, ...?aliases[bank.name]]) {
      final code = liveCodes[_key(candidate)];
      if (code != null) return code.code;
    }
    return null;
  }

  static String _key(String value) =>
      value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
}
