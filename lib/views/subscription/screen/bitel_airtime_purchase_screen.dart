import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../base/api/services/vtuagent_service.dart';
import '../../../base/widgets/vtu_network_logo.dart';
import '../../../base/utils/local_storage.dart';

class BitelAirtimePurchaseScreen extends StatefulWidget {
  const BitelAirtimePurchaseScreen({super.key});
  @override
  State<BitelAirtimePurchaseScreen> createState() => _AirtimeState();
}

class _AirtimeState extends State<BitelAirtimePurchaseScreen> {
  static const yellow = Color(0xFFFCD402);
  static const sellingDiscount = .035;
  static const amounts = [50, 100, 200, 500, 1000, 2000];
  final phone = TextEditingController();
  final custom = TextEditingController();
  late VtuNetwork network;
  int? selected;

  String _naira(num value) =>
      '\u20A6${value.toStringAsFixed(value % 1 == 0 ? 0 : 2)}';

  double _sellingPrice(int amount) => amount * (1 - sellingDiscount);

  @override
  void initState() {
    super.initState();
    final id = Get.arguments is Map
        ? (Get.arguments as Map)['network']?.toString()
        : null;
    network = VtuAgentService.byId(id);
    phone.text = LocalStorage.phoneNumber.replaceFirst(RegExp(r'^\+234'), '0');
  }

  @override
  void dispose() {
    phone.dispose();
    custom.dispose();
    super.dispose();
  }

  void pickNetwork() => showModalBottomSheet<void>(
        context: context,
        backgroundColor: const Color(0xFF222222),
        builder: (context) => SafeArea(
            child: Column(
          mainAxisSize: MainAxisSize.min,
          children: VtuAgentService.supportedNetworks
              .map((item) => ListTile(
                    leading: VtuNetworkLogo(network: item, size: 40),
                    title: Text(item.name,
                        style: const TextStyle(color: Colors.white)),
                    onTap: () {
                      setState(() => network = item);
                      Navigator.pop(context);
                    },
                  ))
              .toList(),
        )),
      );

  void pay() {
    final recipient = phone.text.trim();
    final amount = selected ?? int.tryParse(custom.text.trim());
    if (!RegExp(r'^0[789][01]\d{8}$').hasMatch(recipient)) {
      Get.snackbar(
          'Phone number needed', 'Enter a valid Nigerian mobile number.');
      return;
    }
    if (amount == null || amount < 50 || amount > 500000) {
      Get.snackbar('Amount needed', 'Enter an amount from ₦50 to ₦500,000.');
      return;
    }
    Get.snackbar('Checkout unavailable',
        'Airtime checkout needs the secure VTUAgent backend connection.');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFF0C0C0C),
        body: SafeArea(
            child: ListView(children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 22),
            decoration: const BoxDecoration(
                color: Color(0xFF191919),
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(18))),
            child: Column(children: [
              Row(children: [
                IconButton(
                    onPressed: Get.back,
                    icon: const Icon(Icons.arrow_back_ios_new,
                        color: Colors.white, size: 20)),
                const Expanded(
                    child: Text('Airtime',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700))),
                TextButton(
                    onPressed: () => Get.snackbar(
                        'History', 'Airtime history is not available yet.'),
                    child:
                        const Text('History', style: TextStyle(color: yellow))),
              ]),
              const SizedBox(height: 25),
              Row(children: [
                InkWell(
                    onTap: pickNetwork,
                    child: Row(children: [
                      VtuNetworkLogo(network: network, size: 42),
                      const Icon(Icons.arrow_drop_down, color: Colors.white70)
                    ])),
                Container(
                    width: 1,
                    height: 32,
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                    color: Colors.white24),
                Expanded(
                    child: TextField(
                        controller: phone,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(11)
                        ],
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w700),
                        decoration: const InputDecoration(
                            border: InputBorder.none,
                            hintText: 'Phone number',
                            hintStyle: TextStyle(color: Colors.white38)))),
                const Icon(Icons.person_rounded, color: yellow, size: 24),
              ]),
              Divider(color: Colors.white.withValues(alpha: .12)),
            ]),
          ),
          Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF303030), Color(0xFF181818)]),
                  borderRadius: BorderRadius.circular(16),
                  border:
                      Border.all(color: Colors.white.withValues(alpha: .13)),
                  boxShadow: const [
                    BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 16,
                        offset: Offset(0, 7))
                  ],
                ),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Top up',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w700)),
                      const SizedBox(height: 18),
                      GridView.builder(
                        itemCount: amounts.length,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 9,
                                mainAxisSpacing: 10,
                                childAspectRatio: .92),
                        itemBuilder: (context, index) {
                          final amount = amounts[index];
                          final active = selected == amount;
                          return InkWell(
                              onTap: () => setState(() {
                                    selected = amount;
                                    custom.clear();
                                  }),
                              child: Container(
                                  padding:
                                      const EdgeInsets.fromLTRB(7, 8, 7, 7),
                                  decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                          colors: active
                                              ? [
                                                  const Color(0xFF544708),
                                                  const Color(0xFF27220D)
                                                ]
                                              : [
                                                  const Color(0xFF3A3A3A),
                                                  const Color(0xFF252525)
                                                ]),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                          color: active
                                              ? yellow
                                              : Colors.white
                                                  .withValues(alpha: .08))),
                                  child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text('${_naira(amount)} airtime',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                                color: active
                                                    ? yellow
                                                    : Colors.white,
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700)),
                                        const SizedBox(height: 5),
                                        Text(
                                            'Sell for ${_naira(_sellingPrice(amount))}',
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                                color: Color(0xFF62D5A4),
                                                fontSize: 10,
                                                fontWeight: FontWeight.w600)),
                                      ])));
/*                                   child: Text(
                                      '₦${amount.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',')}',
                                      style: TextStyle(
                                          color: active ? yellow : Colors.white,
                                          fontSize: 18,
                                       fontWeight: FontWeight.w700)))); */
                        },
                      ),
                      const SizedBox(height: 27),
                      Row(children: [
                        const Text('₦',
                            style: TextStyle(color: yellow, fontSize: 25)),
                        const SizedBox(width: 10),
                        Expanded(
                            child: TextField(
                                controller: custom,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly
                                ],
                                onChanged: (_) =>
                                    setState(() => selected = null),
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 17),
                                decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    hintText: '50 - 500,000',
                                    hintStyle:
                                        TextStyle(color: Colors.white38)))),
                        SizedBox(
                            width: 70,
                            height: 38,
                            child: ElevatedButton(
                                onPressed: pay,
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: yellow,
                                    foregroundColor: Colors.black,
                                    padding: EdgeInsets.zero,
                                    shape: const StadiumBorder()),
                                child: const Text('Pay',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w700)))),
                      ]),
                      Divider(color: Colors.white.withValues(alpha: .12)),
                    ]),
              )),
        ])),
      );
}
