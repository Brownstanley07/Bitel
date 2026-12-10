import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

import '../../../base/api/endpoint/api_endpoint.dart';
import '../../../base/api/services/bank_directory_service.dart';
import '../../../base/api/services/deposit_service.dart';
import '../../shared/bitel_success_screen.dart';

class BitelBankWithdrawScreen extends StatefulWidget {
  const BitelBankWithdrawScreen({super.key});

  @override
  State<BitelBankWithdrawScreen> createState() =>
      _BitelBankWithdrawScreenState();
}

class _BitelBankWithdrawScreenState extends State<BitelBankWithdrawScreen> {
  static const _emerald = Color(0xFFFCD402);
  static const _emeraldDark = Color(0xFFFCD402);
  static const _bgGrey = Color(0xFF0C0C0C);
  static const _cardColor = Color(0xFF171717);
  static const _surfaceMuted = Color(0xFF262628);
  static const _dividerColor = Color(0xFF2C2C2E);
  static const _softAccentBg = Color(0xFF26200A);
  static const _textDark = Colors.white;
  static const _textMuted = Color(0xFF9CA3AF);

  final account = TextEditingController();
  final amount = TextEditingController();
  final remark = TextEditingController();
  final banks = BankDirectoryService.fetchNigerianBanks();
  NigerianBank? selected;
  String? accountName;
  String? error;
  bool checking = false;
  bool amountStep = false;
  bool _showKeypad = true;
  static const _recentBanksKey = 'recent_withdraw_banks';
  final _box = GetStorage();

  List<String> get _recentBankCodes {
    final raw = _box.read<List<dynamic>>(_recentBanksKey);
    if (raw == null) return const [];
    return raw.map((e) => e.toString()).toList();
  }

  void _saveRecentBank(NigerianBank bank) {
    final updated = [
      bank.code,
      ..._recentBankCodes.where((code) => code != bank.code),
    ].take(4).toList();
    _box.write(_recentBanksKey, updated);
  }

  @override
  void dispose() {
    account.dispose();
    amount.dispose();
    remark.dispose();
    super.dispose();
  }

  Future<void> verifyAccount() async {
    if (selected == null || account.text.length != 10) {
      setState(
          () => error = 'Select a bank and enter a 10-digit account number.');
      return;
    }
    setState(() {
      checking = true;
      error = null;
      accountName = null;
    });
    try {
      final token = await FirebaseAuth.instance.currentUser?.getIdToken(true);
      if (token == null) throw StateError('Sign in to verify your account.');
      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/firebase/user/withdraw/resolve'),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token'
            },
            body: jsonEncode(
                {'bank_code': selected!.code, 'account_number': account.text}),
          )
          .timeout(const Duration(seconds: 20));
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode != 200)
        throw StateError(
            data['message']?.toString() ?? 'Could not verify account.');
      if (mounted)
        setState(() => accountName = data['account_name']?.toString());
    } catch (failure) {
      if (mounted)
        setState(
            () => error = failure.toString().replaceFirst('Bad state: ', ''));
    } finally {
      if (mounted) setState(() => checking = false);
    }
  }

  Future<void> _submitWithdrawal() async {
    try {
      final token = await FirebaseAuth.instance.currentUser?.getIdToken(true);
      if (token == null) throw StateError('Sign in to withdraw.');
      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/firebase/user/withdraw/submit'),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token'
            },
            body: jsonEncode({
              'bank_code': selected!.code,
              'account_number': account.text,
              'amount': amount.text.replaceAll(',', '')
            }),
          )
          .timeout(const Duration(seconds: 30));
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode != 200)
        throw StateError(data['message']?.toString() ??
            'Withdrawal could not be submitted.');
      Get.to(() => BitelSuccessScreen(
            message: 'Your withdrawal request was submitted successfully',
            destination: account.text,
            transactionId:
                data['reference']?.toString() ?? 'Pending processing',
            paymentMethod: 'Bank Transfer',
            amount: double.tryParse(amount.text.replaceAll(',', '')) ?? 0,
          ));
    } catch (failure) {
      Get.snackbar('Withdrawal failed',
          failure.toString().replaceFirst('Bad state: ', ''));
    }
  }

  String _formatAccountNo(String raw) {
    if (raw.length != 10) return raw;
    return '${raw.substring(0, 3)} ${raw.substring(3, 6)} ${raw.substring(6, 10)}';
  }

  Widget _reviewTabPill(String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        decoration: const BoxDecoration(
          color: _softAccentBg,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(10)),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: _emerald,
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      );

  void reviewRecipient() {
    if (accountName == null) {
      verifyAccount();
      return;
    }
    showDialog<void>(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogContext) => Dialog(
        backgroundColor: _cardColor,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: InkWell(
                  onTap: () => Navigator.pop(dialogContext),
                  borderRadius: BorderRadius.circular(20),
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(Icons.close, color: _textMuted, size: 20),
                  ),
                ),
              ),
              const Text(
                'Transfer to',
                style: TextStyle(
                  color: _textDark,
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFF1F1F22),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _dividerColor),
                ),
                child: Column(
                  children: [
                    _reviewTabPill('Name'),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                      child: Text(
                        accountName!.toUpperCase(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: _emeraldDark,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                        ),
                      ),
                    ),
                    const Divider(height: 1, color: _dividerColor),
                    _reviewTabPill('Bank'),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              selected!.name,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: _textDark,
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: _dividerColor),
                    _reviewTabPill('Account No.'),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                      child: Text(
                        _formatAccountNo(account.text),
                        style: const TextStyle(
                          color: _textDark,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Kindly review the details before proceeding. Please note that successful transfers cannot be reversed.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _textMuted,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _softAccentBg,
                        foregroundColor: _emerald,
                        elevation: 0,
                        minimumSize: const Size.fromHeight(48),
                        shape: const StadiumBorder(),
                      ),
                      child: const Text(
                        'Recheck',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        setState(() => amountStep = true);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _emerald,
                        foregroundColor: Colors.black,
                        elevation: 0,
                        minimumSize: const Size.fromHeight(48),
                        shape: const StadiumBorder(),
                      ),
                      child: const Text(
                        'Continue',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showBankPicker() async {
    final bankList = await banks;
    if (!mounted) return;
    final searchController = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _cardColor,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          final query = searchController.text.trim().toLowerCase();
          final filtered = query.isEmpty
              ? bankList
              : bankList
                  .where((b) => b.name.toLowerCase().contains(query))
                  .toList();
          return DraggableScrollableSheet(
            initialChildSize: 0.75,
            minChildSize: 0.5,
            maxChildSize: 0.92,
            expand: false,
            builder: (_, scrollController) => Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Select Bank',
                  style: TextStyle(
                    color: _textDark,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: TextField(
                    controller: searchController,
                    onChanged: (_) => setSheetState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search bank name',
                      hintStyle: const TextStyle(color: _textMuted),
                      prefixIcon: const Icon(Icons.search, color: _textMuted),
                      filled: true,
                      fillColor: _bgGrey,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Builder(builder: (context) {
                    final recentCodes =
                        query.isEmpty ? _recentBankCodes : <String>[];
                    final recentBanks = recentCodes
                        .map(
                            (code) => filtered.cast<NigerianBank?>().firstWhere(
                                  (b) => b?.code == code,
                                  orElse: () => null,
                                ))
                        .whereType<NigerianBank>()
                        .toList();

                    Widget buildBankTile(NigerianBank bank) {
                      final isSelected = selected?.code == bank.code;
                      return ListTile(
                        title: Text(
                          bank.name,
                          style: TextStyle(
                            color: _textDark,
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                        trailing: isSelected
                            ? const Icon(Icons.check_circle, color: _emerald)
                            : null,
                        onTap: () {
                          Navigator.pop(sheetContext);
                          _saveRecentBank(bank);
                          setState(() {
                            selected = bank;
                            accountName = null;
                            error = null;
                          });
                          if (account.text.length == 10) {
                            verifyAccount();
                          }
                        },
                      );
                    }

                    return ListView(
                      controller: scrollController,
                      children: [
                        if (recentBanks.isNotEmpty) ...[
                          const Padding(
                            padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
                            child: Text(
                              'Recently Used',
                              style: TextStyle(
                                color: _textMuted,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          ...recentBanks.map(buildBankTile),
                          const Divider(height: 16, color: Color(0xFFF3F4F6)),
                          const Padding(
                            padding: EdgeInsets.fromLTRB(16, 4, 16, 4),
                            child: Text(
                              'All Banks',
                              style: TextStyle(
                                color: _textMuted,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                        ...filtered.map(buildBankTile),
                      ],
                    );
                  }),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _bankAvatar(dynamic bank) {
    if (bank == null) {
      return Container(
        width: 34,
        height: 34,
        decoration: const BoxDecoration(
          color: Color(0xFFF3F4F6),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.account_balance_outlined,
            color: _textMuted, size: 18),
      );
    }
    final String bankName = bank is NigerianBank ? bank.name : bank.toString();
    final String? logoUrl = bank is NigerianBank ? bank.logoUrl : null;
    Widget fallback() {
      final words = bankName.trim().split(RegExp(r'\s+'));
      final initials = words.length >= 2
          ? '${words[0][0]}${words[1][0]}'.toUpperCase()
          : bankName.substring(0, bankName.length >= 2 ? 2 : 1).toUpperCase();
      return Container(
        color: const Color(0xFF0F2942),
        alignment: Alignment.center,
        child: Text(
          initials,
          style: const TextStyle(
            color: Color(0xFFFACC15),
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    return ClipOval(
      child: Container(
        width: 34,
        height: 34,
        color: const Color(0xFFF3F4F6),
        child: logoUrl == null
            ? fallback()
            : Image.network(
                logoUrl,
                width: 34,
                height: 34,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => fallback(),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: _bgGrey,
        appBar: AppBar(
          backgroundColor: _cardColor,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
          leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new,
                  color: _textDark, size: 20),
              onPressed: () => amountStep
                  ? setState(() => amountStep = false)
                  : Navigator.pop(context)),
          title: const Text(
            'Transfer To Bank Account',
            style: TextStyle(
              color: _textDark,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        body: amountStep
            ? Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      children: _amountContent(),
                    ),
                  ),
                  _buildAmountKeypad(),
                ],
              )
            : Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      children: _recipientContent(),
                    ),
                  ),
                  if (_showKeypad) _buildNumericKeypad(),
                ],
              ),
      );

  void _onKeyTap(String digit) {
    if (account.text.length >= 10) return;
    setState(() {
      account.text = '${account.text}$digit';
      account.selection = TextSelection.fromPosition(
        TextPosition(offset: account.text.length),
      );
      accountName = null;
      error = null;
    });
    if (account.text.length == 10 && selected != null) {
      verifyAccount();
    }
  }

  void _onBackspaceTap() {
    if (account.text.isEmpty) return;
    setState(() {
      account.text = account.text.substring(0, account.text.length - 1);
      account.selection = TextSelection.fromPosition(
        TextPosition(offset: account.text.length),
      );
      accountName = null;
      error = null;
    });
  }

  Widget _buildNumericKeypad() {
    return Container(
      color: const Color(0xFF121214),
      padding: EdgeInsets.fromLTRB(
        6,
        6,
        6,
        MediaQuery.of(context).padding.bottom > 0
            ? MediaQuery.of(context).padding.bottom
            : 8,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _keypadRow([
            _keypadDigit('1', ''),
            _keypadDigit('2', 'ABC'),
            _keypadDigit('3', 'DEF'),
          ]),
          const SizedBox(height: 7),
          _keypadRow([
            _keypadDigit('4', 'GHI'),
            _keypadDigit('5', 'JKL'),
            _keypadDigit('6', 'MNO'),
          ]),
          const SizedBox(height: 7),
          _keypadRow([
            _keypadDigit('7', 'PQRS'),
            _keypadDigit('8', 'TUV'),
            _keypadDigit('9', 'WXYZ'),
          ]),
          const SizedBox(height: 7),
          _keypadRow([
            const SizedBox.shrink(),
            _keypadDigit('0', ''),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _onBackspaceTap,
                borderRadius: BorderRadius.circular(6),
                child: const SizedBox(
                  height: 46,
                  child: Center(
                    child: Icon(
                      Icons.backspace_outlined,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ),
          ]),
          const SizedBox(height: 16),
          Container(
            width: 134,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.white54,
              borderRadius: BorderRadius.circular(2.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _keypadRow(List<Widget> children) => Row(
        children: [
          Expanded(child: children[0]),
          const SizedBox(width: 6),
          Expanded(child: children[1]),
          const SizedBox(width: 6),
          Expanded(child: children[2]),
        ],
      );

  Widget _keypadDigit(String digit, String letters) => Material(
        color: const Color(0xFF242426),
        borderRadius: BorderRadius.circular(5),
        elevation: 0.8,
        shadowColor: const Color(0x66000000),
        child: InkWell(
          onTap: () => _onKeyTap(digit),
          borderRadius: BorderRadius.circular(5),
          child: SizedBox(
            height: 46,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  digit,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w400,
                    height: 1.05,
                  ),
                ),
                if (letters.isNotEmpty)
                  Text(
                    letters,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                      height: 1.1,
                    ),
                  ),
              ],
            ),
          ),
        ),
      );

  List<Widget> _recipientContent() => [
        _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Recipient Account',
              style: TextStyle(
                  color: _textDark, fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          TextField(
            controller: account,
            readOnly: true,
            showCursor: true,
            autofocus: true,
            onTap: () => setState(() => _showKeypad = true),
            cursorColor: _emerald,
            onChanged: (val) {
              setState(() {
                accountName = null;
                error = null;
              });
              if (val.length == 10 && selected != null) {
                verifyAccount();
              }
            },
            style: const TextStyle(
              color: _textDark,
              fontSize: 17,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.4,
            ),
            keyboardType: TextInputType.number,
            maxLength: 10,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              hintText: 'Enter 10-digit account number',
              hintStyle: const TextStyle(color: _textMuted, fontSize: 16),
              counterText: '',
              border: InputBorder.none,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              suffixIcon: account.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.cancel,
                          color: Color(0xFFD1D5DB), size: 20),
                      onPressed: () => setState(() {
                        account.clear();
                        accountName = null;
                        error = null;
                      }),
                    )
                  : null,
            ),
          ),
          const Divider(height: 1, thickness: 1, color: _dividerColor),
          InkWell(
            onTap: _showBankPicker,
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      selected?.name ?? 'Select Bank',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: selected != null ? _textDark : _textMuted,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: _textMuted, size: 22),
                ],
              ),
            ),
          ),
          if (checking) ...[
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: _softAccentBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: _emerald,
                    ),
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Verifying account...',
                    style: TextStyle(
                      color: _emeraldDark,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (accountName != null) ...[
            const SizedBox(height: 6),
            Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                    color: _softAccentBg,
                    borderRadius: BorderRadius.circular(10)),
                child: Row(children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                      color: _emerald,
                      shape: BoxShape.circle,
                    ),
                    child:
                        const Icon(Icons.check, color: Colors.black, size: 13),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Text(accountName!.toUpperCase(),
                          style: const TextStyle(
                              color: _emeraldDark,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600)))
                ])),
          ],
          if (error != null)
            Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(error!,
                    style: const TextStyle(
                        color: Colors.redAccent, fontSize: 13))),
          const SizedBox(height: 20),
          ElevatedButton(
              onPressed: checking
                  ? null
                  : accountName == null
                      ? verifyAccount
                      : reviewRecipient,
              style: ElevatedButton.styleFrom(
                  backgroundColor: _emerald,
                  disabledBackgroundColor: _emerald.withValues(alpha: 0.45),
                  foregroundColor: Colors.black,
                  elevation: 0,
                  minimumSize: const Size.fromHeight(50),
                  shape: const StadiumBorder()),
              child: Text(
                checking ? 'Verifying...' : 'Next',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              )),
        ])),
      ];

  void _onAmountKeyTap(String key) {
    final current = amount.text.replaceAll(',', '');
    if (key == '.' && current.contains('.')) return;
    if (key == '.' && current.isEmpty) {
      setState(() => amount.text = '0.');
      return;
    }
    setState(() {
      amount.text = _formatAmountInput('$current$key');
      amount.selection = TextSelection.fromPosition(
        TextPosition(offset: amount.text.length),
      );
    });
  }

  void _onAmountBackspace() {
    if (amount.text.isEmpty) return;
    setState(() {
      final raw = amount.text.replaceAll(',', '');
      amount.text = _formatAmountInput(raw.substring(0, raw.length - 1));
      amount.selection = TextSelection.fromPosition(
        TextPosition(offset: amount.text.length),
      );
    });
  }

  Widget _buildAmountKeypad() {
    final hasAmount =
        (double.tryParse(amount.text.replaceAll(',', '')) ?? 0) > 0;
    const keyHeight = 48.0;
    const gap = 7.0;

    Widget numKey(String label) => Material(
          color: _surfaceMuted,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            onTap: () => _onAmountKeyTap(label),
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: keyHeight,
              child: Center(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: _textDark,
                    fontSize: 22,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        );

    return Container(
      color: const Color(0xFF121214),
      padding: EdgeInsets.fromLTRB(
        8,
        8,
        8,
        MediaQuery.of(context).padding.bottom > 0
            ? MediaQuery.of(context).padding.bottom
            : 8,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: numKey('1')),
                        const SizedBox(width: gap),
                        Expanded(child: numKey('2')),
                        const SizedBox(width: gap),
                        Expanded(child: numKey('3')),
                      ],
                    ),
                    const SizedBox(height: gap),
                    Row(
                      children: [
                        Expanded(child: numKey('4')),
                        const SizedBox(width: gap),
                        Expanded(child: numKey('5')),
                        const SizedBox(width: gap),
                        Expanded(child: numKey('6')),
                      ],
                    ),
                    const SizedBox(height: gap),
                    Row(
                      children: [
                        Expanded(child: numKey('7')),
                        const SizedBox(width: gap),
                        Expanded(child: numKey('8')),
                        const SizedBox(width: gap),
                        Expanded(child: numKey('9')),
                      ],
                    ),
                    const SizedBox(height: gap),
                    Row(
                      children: [
                        Expanded(child: numKey('.')),
                        const SizedBox(width: gap),
                        Expanded(flex: 2, child: numKey('0')),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: gap),
              Expanded(
                flex: 1,
                child: Column(
                  children: [
                    Material(
                      color: _surfaceMuted,
                      borderRadius: BorderRadius.circular(8),
                      child: InkWell(
                        onTap: _onAmountBackspace,
                        borderRadius: BorderRadius.circular(8),
                        child: const SizedBox(
                          height: keyHeight,
                          child: Center(
                            child: Icon(
                              Icons.backspace,
                              color: _textDark,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: gap),
                    Material(
                      color: hasAmount
                          ? _emerald
                          : _emerald.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(8),
                      child: InkWell(
                        onTap: hasAmount ? _showPaymentSheet : null,
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          height: keyHeight * 3 + gap * 2,
                          child: Center(
                            child: Text(
                              'Confirm',
                              style: TextStyle(
                                color:
                                    hasAmount ? Colors.black : Colors.white54,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: 134,
            height: 5,
            decoration: BoxDecoration(
              color: _textDark,
              borderRadius: BorderRadius.circular(2.5),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _amountContent() {
    const quickAmounts = [
      (500, '₦500'),
      (1000, '₦1,000'),
      (2000, '₦2,000'),
      (5000, '₦5,000'),
      (10000, '₦10,000'),
    ];
    return [
      _card(Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Amount',
            style: TextStyle(
              color: _textDark,
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                '₦',
                style: TextStyle(
                  color: _textDark,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: TextField(
                  controller: amount,
                  readOnly: true,
                  showCursor: true,
                  cursorColor: _emerald,
                  style: const TextStyle(
                    color: _textDark,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 6),
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 1, thickness: 1, color: _emerald),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: quickAmounts
                .map(
                  (item) => InkWell(
                    onTap: () => setState(() {
                      amount.text = _formatAmountInput(item.$1.toString());
                      amount.selection = TextSelection.fromPosition(
                        TextPosition(offset: amount.text.length),
                      );
                    }),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: _surfaceMuted,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        item.$2,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      )),
    ];
  }

  String _formatAmount(String raw) {
    final value = double.tryParse(raw.replaceAll(',', '')) ?? 0;
    return _formatAmountInput(value.toStringAsFixed(2));
  }

  String _formatAmountInput(String raw) {
    if (raw.isEmpty) return '';
    final parts = raw.split('.');
    final integer = parts.first.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    final groups = <String>[];
    for (var end = integer.length; end > 0; end -= 3) {
      final start = (end - 3).clamp(0, end);
      groups.insert(0, integer.substring(start, end));
    }
    final formatted = groups.join(',');
    return parts.length > 1
        ? '$formatted.${parts.sublist(1).join('.')}'
        : formatted;
  }

  Future<void> _showPaymentSheet() async {
    final formattedAmount = _formatAmount(amount.text);
    final withdrawalAmount =
        double.tryParse(amount.text.replaceAll(',', '')) ?? 0;
    const paystackFee = 10.00;
    final earningsBalance = await DepositService.earningBalance();
    final totalDebit = withdrawalAmount;
    final recipientAmount = withdrawalAmount - paystackFee;
    if (!mounted) return;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _bgGrey,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(sheetContext),
                    borderRadius: BorderRadius.circular(20),
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child:
                          Icon(Icons.close, color: Color(0xFF6B7280), size: 22),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '₦$formattedAmount',
                style: const TextStyle(
                  color: _textDark,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _cardColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Bank',
                            style:
                                TextStyle(color: _textMuted, fontSize: 13.5)),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 22,
                              height: 22,
                              child: _bankAvatar(selected),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              selected?.name ?? '',
                              style: const TextStyle(
                                color: _textDark,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _sheetRow('Account Number', account.text),
                    const SizedBox(height: 14),
                    _sheetRow('Name', (accountName ?? '').toUpperCase()),
                    const SizedBox(height: 14),
                    _sheetRow('Amount', '₦$formattedAmount'),
                    const SizedBox(height: 14),
                    _sheetRow('Bitel Charge',
                        '₦${_formatAmount(paystackFee.toString())}'),
                    const SizedBox(height: 14),
                    _sheetRow('You receive',
                        '₦${_formatAmount(recipientAmount.toString())}'),
                    const SizedBox(height: 14),
                    _sheetRow('Total debit',
                        '₦${_formatAmount(totalDebit.toString())}'),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text(
                    'Payment Method',
                    style: TextStyle(color: Color(0xFF6B7280), fontSize: 13.5),
                  ),
                  Row(
                    children: [
                      Text(
                        'All',
                        style:
                            TextStyle(color: Color(0xFF6B7280), fontSize: 13.5),
                      ),
                      Icon(Icons.chevron_right,
                          color: Color(0xFF6B7280), size: 18),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _cardColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          decoration: const BoxDecoration(
                            color: _softAccentBg,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.account_balance_wallet,
                              color: _emerald, size: 13),
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Available Balance',
                            style: TextStyle(
                              color: _textDark,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const Icon(Icons.check_circle,
                            color: _emerald, size: 22),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(height: 1, color: _dividerColor),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Wallet',
                          style: TextStyle(color: _textMuted, fontSize: 13.5),
                        ),
                        Text(
                          '-₦${_formatAmount(totalDebit.toString())}',
                          style: const TextStyle(
                            color: _textDark,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Available earnings: ₦${_formatAmount(earningsBalance.toString())}',
                style: const TextStyle(color: _textMuted, fontSize: 13),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: (earningsBalance * 100).round() >=
                            (totalDebit * 100).round() &&
                        recipientAmount > 0
                    ? () {
                        Navigator.pop(sheetContext);
                        _submitWithdrawal();
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _emerald,
                  foregroundColor: Colors.black,
                  elevation: 0,
                  minimumSize: const Size.fromHeight(52),
                  shape: const StadiumBorder(),
                ),
                child: const Text(
                  'Withdraw',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sheetRow(String label, String value) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(color: _textMuted, fontSize: 13.5)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: _textDark,
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      );

  Widget _card(Widget content) => Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: _cardColor, borderRadius: BorderRadius.circular(16)),
      child: content);
}
