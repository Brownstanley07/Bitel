part of 'transaction_history_screen.dart';

class TransactionHistoryMobileScreen extends StatefulWidget {
  const TransactionHistoryMobileScreen({super.key});

  @override
  State<TransactionHistoryMobileScreen> createState() => _TransactionHistoryMobileState();
}

class _HistoryEmptyArt extends StatelessWidget {
  const _HistoryEmptyArt();

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 195,
    height: 160,
    child: Stack(alignment: Alignment.center, children: [
      Positioned(left: 12, top: 43, child: _miniCard()),
      Positioned(right: 12, top: 43, child: _miniCard()),
      Transform.rotate(angle: -.75,
        child: const Align(alignment: Alignment(0.85, 0.95),
          child: SizedBox(width: 20, height: 65,
            child: DecoratedBox(decoration: BoxDecoration(
              color: Color(0xFF9BA7BE), borderRadius: BorderRadius.all(Radius.circular(3))))))),
      Container(width: 112, height: 112,
        decoration: BoxDecoration(shape: BoxShape.circle,
          color: const Color(0xFF11131B).withValues(alpha: .8),
          border: Border.all(color: const Color(0xFF9BA7BE), width: 10)),
        child: Center(child: Container(width: 50, height: 72,
          decoration: BoxDecoration(color: const Color(0xFF555E73),
            borderRadius: BorderRadius.circular(4)),
          child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            CircleAvatar(radius: 12, backgroundColor: Color(0xFFAAB4C7),
              child: Icon(Icons.person, size: 15, color: Color(0xFF555E73))),
            SizedBox(height: 9),
            SizedBox(width: 26, height: 3, child: ColoredBox(color: Color(0xFFAAB4C7))),
            SizedBox(height: 5),
            SizedBox(width: 20, height: 3, child: ColoredBox(color: Color(0xFFAAB4C7))),
          ])))),
    ]),
  );

  Widget _miniCard() => Container(width: 57, height: 48,
    decoration: BoxDecoration(color: const Color(0xFF303648),
      borderRadius: BorderRadius.circular(3)),
    child: const Icon(Icons.person, size: 26, color: Color(0xFF657086)));
}

class _TransactionHistoryMobileState extends State<TransactionHistoryMobileScreen> {
  static const yellow = Color(0xFFFCD402);
  final controller = Get.find<TransactionHistoryController>();
  bool subscription = true;

  bool _isSubscription(dynamic item) {
    final label = '${item.type} ${item.remark ?? ''}'.toLowerCase();
    return label.contains('data') || label.contains('subscription') || label.contains('bundle');
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final name = LocalStorage.fullName.trim().isNotEmpty
        ? LocalStorage.fullName.trim() : (user?.displayName ?? 'Bitel user');
    final phone = LocalStorage.phoneNumber.trim();
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(bottom: false, child: Column(children: [
        SizedBox(height: 70, child: Row(children: [
          IconButton(onPressed: Get.back, icon: const Icon(Icons.arrow_back_ios_new,
            color: Colors.white, size: 20)),
          const Expanded(child: Text('Transaction History', textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600))),
          const SizedBox(width: 48),
        ])),
        SizedBox(height: 76, child: Padding(padding: const EdgeInsets.fromLTRB(18, 4, 18, 4),
          child: Row(children: [
            CircleAvatar(radius: 24, backgroundColor: const Color(0xFF292929),
              child: Text(name.isEmpty ? 'B' : name[0].toUpperCase(),
                style: const TextStyle(color: Colors.white, fontSize: 20))),
            const SizedBox(width: 16),
            Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start, children: [
              Flexible(child: FittedBox(fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 17)))),
              Flexible(child: FittedBox(fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(phone.isEmpty ? 'No phone number saved' : phone,
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 17)))),
            ])),
          ]))),
        Container(width: double.infinity, padding: const EdgeInsets.fromLTRB(27, 14, 18, 14),
          color: const Color(0xFF101010),
          child: const Row(children: [
            Expanded(child: Text('You can View all your completed purchases through multiple channels for the last 6 months',
              style: TextStyle(color: Color(0xFFBDBDC0), fontSize: 12.5, height: 1.4))),
            SizedBox(width: 20),
            CircleAvatar(radius: 13, backgroundColor: Color(0xFF666668),
              child: Text('!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
          ])),
        Container(height: 48, color: const Color(0xFF1B1B1B),
          child: Row(children: [
            _tab('Recharge', false),
            _tab('Subscription', true),
          ])),
        Expanded(child: Obx(() {
          if (controller.isLoading && controller.transactionsList.isEmpty) {
            return ShimmerListWidget(isLoading: true);
          }
          final records = controller.visibleTransactions.where((item) =>
              _isSubscription(item) == subscription).toList();
          if (records.isEmpty) return RefreshIndicator(color: yellow,
            onRefresh: () async { await controller.getTransactionHistory(); },
            child: ListView(physics: const AlwaysScrollableScrollPhysics(), children: [
              SizedBox(height: MediaQuery.sizeOf(context).height * .13),
              const Center(child: _HistoryEmptyArt()),
              const SizedBox(height: 24),
              Center(child: Text(subscription ? 'No subscription history Yet' : 'No recharge history Yet',
                style: const TextStyle(color: Colors.white, fontSize: 20))),
              const SizedBox(height: 15),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 50),
                child: Text(subscription
                    ? 'You currently do not have any subscription history.'
                    : 'You currently do not have any recharge history.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 17, height: 1.45))),
            ]));
          return RefreshIndicator(color: yellow,
            onRefresh: () async { await controller.getTransactionHistory(); },
            child: ListView.builder(padding: const EdgeInsets.fromLTRB(16, 18, 16, 100),
              itemCount: records.length, itemBuilder: (_, index) => _record(records[index])));
        })),
      ])),
    );
  }

  Widget _tab(String label, bool value) => Expanded(child: InkWell(
    onTap: () => setState(() => subscription = value),
    child: Column(children: [
      Expanded(child: Center(child: Text(label,
        style: TextStyle(color: subscription == value ? Colors.white : Colors.white60,
          fontSize: 17, fontWeight: FontWeight.w600)))),
      Container(height: 4, color: subscription == value ? yellow : Colors.transparent),
    ]),
  ));

  Widget _record(dynamic item) {
    final amount = num.tryParse(item.requestAmount.toString()) ?? 0;
    final label = item.remark?.toString().trim().isNotEmpty == true
        ? item.remark.toString() : item.type.toString().replaceAll('-', ' ');
    final credit = item.type.toString().toLowerCase().contains('add-money') ||
        label.toLowerCase().contains('earning') || label.toLowerCase().contains('refund');
    return Container(margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(color: const Color(0xFF222226),
        borderRadius: BorderRadius.circular(17)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CircleAvatar(backgroundColor: const Color(0xFF343438),
            child: Icon(credit ? Icons.south_west : Icons.north_east, color: yellow)),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: const TextStyle(color: Colors.white,
            fontWeight: FontWeight.w700))),
          Text('${credit ? '+' : '-'}₦${NumberFormat('#,##0.##').format(amount)}',
            style: TextStyle(color: credit ? yellow : Colors.white,
              fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 12),
        Text(DateFormat('d MMM yyyy, h:mm a').format(item.createdAt.toLocal()),
          style: const TextStyle(color: Colors.white60, fontSize: 12)),
        const SizedBox(height: 5),
        Text('Ref: ${item.trxId}', style: const TextStyle(color: Colors.white38,
          fontSize: 11)),
      ]));
  }
}
