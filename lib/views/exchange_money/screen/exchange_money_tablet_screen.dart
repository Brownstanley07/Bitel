part of 'exchange_money_screen.dart';

class ExchangeMoneyTabletScreen extends GetView<ExchangeMoneyController> {
  const ExchangeMoneyTabletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar('ExchangeMoney Tablet Screen'),
      body: _bodyWidget(context),
    );
  }

  _bodyWidget(BuildContext context) {
    return const SafeArea(
      child: Column(
        children: [],
      ),
    );
  }
}
