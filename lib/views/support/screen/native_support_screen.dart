import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../../../base/api/endpoint/api_endpoint.dart';
import '../model/support_ticket_model.dart';

class NativeSupportScreen extends StatefulWidget {
  const NativeSupportScreen({super.key});

  @override
  State<NativeSupportScreen> createState() => _NativeSupportScreenState();
}

class _NativeSupportScreenState extends State<NativeSupportScreen> {
  static const gold = Color(0xFFFFD000);
  final subject = TextEditingController();
  final message = TextEditingController();
  List<SupportTicket> tickets = [];
  SupportTicket? selected;
  Timer? timer;
  bool loading = true;
  bool sending = false;
  String? error;

  @override
  void initState() {
    super.initState();
    _load();
    timer =
        Timer.periodic(const Duration(seconds: 15), (_) => _load(silent: true));
  }

  @override
  void dispose() {
    timer?.cancel();
    subject.dispose();
    message.dispose();
    super.dispose();
  }

  Future<Map<String, dynamic>> _request(String path,
      {Map<String, String>? body}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Sign in to contact support.');
    final token = await user.getIdToken();
    final uri = Uri.parse('${ApiConfig.baseUrl}/firebase/user/support/$path');
    final headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token'
    };
    final response = body == null
        ? await http
            .get(uri, headers: headers)
            .timeout(const Duration(seconds: 20))
        : await http
            .post(uri, headers: headers, body: jsonEncode(body))
            .timeout(const Duration(seconds: 20));
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError(
          data['message']?.toString() ?? 'Support is unavailable.');
    }
    return data;
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent && mounted)
      setState(() {
        loading = true;
        error = null;
      });
    try {
      final rows = <dynamic>[];
      var pageNumber = 1;
      while (true) {
        final result = await _request('tickets?page=$pageNumber');
        final page = Map<String, dynamic>.from(result['data'] ?? {});
        final listing = Map<String, dynamic>.from(page['tickets'] ?? {});
        rows.addAll(listing['data'] as List? ?? []);
        final lastPage =
            int.tryParse('${listing['last_page'] ?? pageNumber}') ?? pageNumber;
        if (pageNumber >= lastPage) break;
        pageNumber++;
      }
      final updated = rows
          .map((row) => SupportTicket.fromJson(Map<String, dynamic>.from(row)))
          .toList();
      if (!mounted) return;
      setState(() {
        tickets = updated;
        if (selected != null) {
          final matches = updated.where((ticket) => ticket.id == selected!.id);
          if (matches.isNotEmpty) selected = matches.first;
        }
        loading = false;
        error = null;
      });
    } catch (failure) {
      if (mounted && !silent)
        setState(() {
          loading = false;
          error = failure.toString().replaceFirst('Bad state: ', '');
        });
    }
  }

  Future<void> _send() async {
    final text = message.text.trim();
    if (text.isEmpty ||
        sending ||
        (selected == null && subject.text.trim().isEmpty)) return;
    setState(() => sending = true);
    try {
      final result = selected == null
          ? await _request('tickets',
              body: {'subject': subject.text.trim(), 'message': text})
          : await _request('tickets/${selected!.id}/replies',
              body: {'message': text});
      final data = Map<String, dynamic>.from(result['data'] ?? {});
      final ticket =
          SupportTicket.fromJson(Map<String, dynamic>.from(data['ticket']));
      if (!mounted) return;
      setState(() {
        selected = ticket;
        message.clear();
        subject.clear();
      });
      await _load(silent: true);
    } catch (failure) {
      if (mounted)
        Get.snackbar('Message not sent',
            failure.toString().replaceFirst('Bad state: ', ''));
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            title: Text(selected?.subject ?? 'Customer Support'),
            leading: selected == null
                ? null
                : IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => setState(() => selected = null)),
            actions: [
              IconButton(onPressed: _load, icon: const Icon(Icons.refresh))
            ]),
        body: SafeArea(
            child: Column(children: [
          Expanded(
              child: loading && tickets.isEmpty
                  ? const Center(child: CircularProgressIndicator(color: gold))
                  : error != null && tickets.isEmpty
                      ? Center(
                          child: TextButton(
                              onPressed: _load,
                              child: Text('$error\nTap to retry',
                                  textAlign: TextAlign.center)))
                      : selected == null
                          ? _ticketList()
                          : _conversation()),
          _composer(),
        ])),
      );

  Widget _ticketList() => RefreshIndicator(
      onRefresh: _load,
      child: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Your conversations',
            style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 14),
        if (tickets.isEmpty)
          const Padding(
              padding: EdgeInsets.symmetric(vertical: 80),
              child: Center(
                  child: Text('Start a conversation below.',
                      style: TextStyle(color: Colors.white70)))),
        for (final ticket in tickets)
          Card(
              color: const Color(0xFF202024),
              child: ListTile(
                  title: Text(ticket.subject,
                      style: const TextStyle(color: Colors.white)),
                  subtitle: Text(
                      ticket.replies.isEmpty
                          ? ticket.message
                          : ticket.replies.last.message,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white70)),
                  trailing: const Icon(Icons.chevron_right, color: gold),
                  onTap: () => setState(() => selected = ticket))),
      ]));

  Widget _conversation() => RefreshIndicator(
      onRefresh: _load,
      child: ListView(padding: const EdgeInsets.all(16), children: [
        for (final reply in selected!.replies)
          Align(
              alignment: reply.senderType == 'ADMIN'
                  ? Alignment.centerLeft
                  : Alignment.centerRight,
              child: Container(
                  constraints: BoxConstraints(
                      maxWidth: MediaQuery.sizeOf(context).width * .8),
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                      color: reply.senderType == 'ADMIN'
                          ? const Color(0xFF242428)
                          : gold,
                      borderRadius: BorderRadius.circular(16)),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(reply.senderType == 'ADMIN' ? 'Support' : 'You',
                            style: TextStyle(
                                color: reply.senderType == 'ADMIN'
                                    ? gold
                                    : Colors.black,
                                fontSize: 11,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 5),
                        Text(reply.message,
                            style: TextStyle(
                                color: reply.senderType == 'ADMIN'
                                    ? Colors.white
                                    : Colors.black)),
                      ])))
      ]));

  Widget _composer() => Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      color: const Color(0xFF171719),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (selected == null)
          TextField(
              controller: subject,
              maxLength: 255,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                  labelText: 'Subject',
                  labelStyle: TextStyle(color: Colors.white70),
                  counterText: '')),
        Row(children: [
          Expanded(
              child: TextField(
                  controller: message,
                  maxLines: 3,
                  minLines: 1,
                  maxLength: 5000,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                      hintText: selected == null
                          ? 'How can we help?'
                          : 'Write a reply',
                      hintStyle: const TextStyle(color: Colors.white54),
                      counterText: ''))),
          IconButton(
              onPressed: sending ? null : _send,
              icon: sending
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: gold))
                  : const Icon(Icons.send_rounded, color: gold)),
        ])
      ]));
}
