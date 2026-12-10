import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'dart:convert';
import '../../../base/api/services/support_push_service.dart';
import '../../../base/utils/basic_import.dart';
import '../model/support_ticket_model.dart';
import '../../dashboard/screen/mtn_drawer_pages.dart' show MtnFloatingZigiBadge;

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});
  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class TawkChatScreen extends StatefulWidget {
  const TawkChatScreen({super.key});

  @override
  State<TawkChatScreen> createState() => _TawkChatScreenState();
}

class _TawkChatScreenState extends State<TawkChatScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  late Future<Map<String, dynamic>> _identity;
  bool _presenceStarted = false;
  bool _chatReady = false;
  late final AnimationController _shimmer = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..repeat();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _identity = SupportPushService.identity();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_presenceStarted) {
      SupportPushService.setChatOpen(state == AppLifecycleState.resumed);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    SupportPushService.setChatOpen(false);
    _shimmer.dispose();
    super.dispose();
  }

  String _chatHtml(Map<String, dynamic> identity) {
    final visitor = jsonEncode({
      'userId': identity['userId'],
      'hash': identity['hash'],
      'name': identity['name'],
      'email': identity['email'],
      'phone': identity['phone'],
    }).replaceAll('</', '<\\/');
    return '''<!doctype html><html><head>
<meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1">
<style>html,body{margin:0;width:100%;height:100%;background:#fff}</style>
<script>
window.Tawk_API=window.Tawk_API||{};
window.Tawk_LoadStart=new Date();
window.Tawk_API.onLoad=function(){
  window.Tawk_API.login($visitor,function(error){
    if(error){
      window.flutter_inappwebview.callHandler('tawkLoginError', String(error));
      window.location.replace('https://tawk.to/chat/6aff57079ef0c93ccefbece9/1k7qmnu7f?layout=modern');
    }
    else {window.Tawk_API.maximize();window.flutter_inappwebview.callHandler('tawkReady');}
  });
};
(function(){var s=document.createElement('script');s.async=true;
s.src='https://embed.tawk.to/6aff57079ef0c93ccefbece9/1k7qmnu7f';
s.charset='UTF-8';s.setAttribute('crossorigin','*');
document.head.appendChild(s);})();
</script></head><body></body></html>''';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
          child: FutureBuilder<Map<String, dynamic>>(
        future: _identity,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Text('Secure support is temporarily unavailable.'),
                const SizedBox(height: 12),
                FilledButton(
                    onPressed: () => setState(() {
                          _identity = SupportPushService.identity();
                        }),
                    child: const Text('Try again')),
              ]),
            );
          }
          if (!snapshot.hasData) return _supportSkeleton();
          if (!_presenceStarted) {
            _presenceStarted = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) SupportPushService.setChatOpen(true);
            });
          }
          return Stack(children: [
            InAppWebView(
              onWebViewCreated: (controller) {
                controller.addJavaScriptHandler(
                    handlerName: 'tawkReady',
                    callback: (_) {
                      if (mounted) setState(() => _chatReady = true);
                    });
                controller.addJavaScriptHandler(
                  handlerName: 'tawkLoginError',
                  callback: (args) {
                    debugPrint(
                        'Tawk secure login failed: ${args.isEmpty ? 'unknown' : args.first}');
                  },
                );
              },
              onLoadStop: (controller, url) {
                if (url?.host == 'tawk.to' && mounted)
                  setState(() => _chatReady = true);
              },
              initialData: InAppWebViewInitialData(
                data: _chatHtml(snapshot.data!),
                baseUrl: WebUri('${ApiConfig.mainDomain}/'),
              ),
              initialSettings: InAppWebViewSettings(
                javaScriptEnabled: true,
                thirdPartyCookiesEnabled: true,
                javaScriptCanOpenWindowsAutomatically: true,
                allowsInlineMediaPlayback: true,
              ),
            ),
            IgnorePointer(
                child: AnimatedOpacity(
              opacity: _chatReady ? 0 : 1,
              duration: const Duration(milliseconds: 280),
              child: _supportSkeleton(),
            )),
          ]);
        },
      )),
    );
  }

  Widget _supportSkeleton() {
    Widget shimmerBox(double height, {double? width, double radius = 10}) =>
        AnimatedBuilder(
            animation: _shimmer,
            builder: (context, _) => Container(
                  width: width,
                  height: height,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(radius),
                    gradient: LinearGradient(
                      begin: Alignment(-1.5 + _shimmer.value * 3, 0),
                      end: Alignment(-.5 + _shimmer.value * 3, 0),
                      colors: const [
                        Color(0xFFE9E9E9),
                        Color(0xFFF9F9F9),
                        Color(0xFFE9E9E9)
                      ],
                    ),
                  ),
                ));
    return ColoredBox(
      color: const Color(0xFFFFD000),
      child: Column(children: [
        Expanded(
            child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 72, 24, 20),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            shimmerBox(32, width: 170),
            const SizedBox(height: 28),
            shimmerBox(15, width: double.infinity),
            const SizedBox(height: 9),
            shimmerBox(15, width: 235),
            const SizedBox(height: 30),
            Container(
                height: 129,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(11)),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      shimmerBox(16, width: 100),
                      const SizedBox(height: 15),
                      shimmerBox(51, width: double.infinity, radius: 5),
                    ])),
            const SizedBox(height: 11),
            Container(
                height: 86,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(11)),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      shimmerBox(16, width: 150),
                      const SizedBox(height: 10),
                      shimmerBox(12, width: 220),
                    ])),
          ]),
        )),
        Container(
            height: 100,
            color: Colors.white,
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  shimmerBox(22, width: 28),
                  shimmerBox(22, width: 28),
                ])),
      ]),
    );
  }
}

class _SupportScreenState extends State<SupportScreen> {
  final loading = false.obs;
  final subject = TextEditingController();
  final message = TextEditingController();
  List<SupportTicket> tickets = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    subject.dispose();
    message.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    await RequestProcess().request<SupportTicketsResponse>(
        fromJson: SupportTicketsResponse.fromJson,
        apiEndpoint: ApiEndpoint.supportTickets,
        isLoading: loading,
        onSuccess: (value) => setState(() => tickets = value?.tickets ?? []));
  }

  Future<void> _create() async {
    if (subject.text.trim().isEmpty || message.text.trim().isEmpty) return;
    await RequestProcess().request<SupportTicketsResponse>(
        fromJson: SupportTicketsResponse.fromJson,
        apiEndpoint: ApiEndpoint.supportTickets,
        isLoading: loading,
        method: HttpMethod.POST,
        body: {'subject': subject.text.trim(), 'message': message.text.trim()},
        showSuccessMessage: true,
        onSuccess: (_) {
          subject.clear();
          message.clear();
          _load();
        });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Customer Support')),
      floatingActionButton: const MtnFloatingZigiBadge(),
      body: Obx(() => loading.value && tickets.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(padding: const EdgeInsets.all(16), children: [
                Card(
                    child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Text('Start a conversation',
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 12),
                              TextField(
                                  controller: subject,
                                  decoration: const InputDecoration(
                                      labelText: 'Subject')),
                              const SizedBox(height: 10),
                              TextField(
                                  controller: message,
                                  maxLines: 4,
                                  decoration: const InputDecoration(
                                      labelText: 'Describe your issue')),
                              const SizedBox(height: 12),
                              FilledButton(
                                  onPressed: loading.value ? null : _create,
                                  child: const Text('Send to support'))
                            ]))),
                const SizedBox(height: 18),
                const Text('Your tickets',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ...tickets.map((ticket) => Card(
                        child: ExpansionTile(
                            title: Text(ticket.subject),
                            subtitle:
                                Text(ticket.status == 1 ? 'Solved' : 'Open'),
                            children: [
                          Padding(
                              padding: const EdgeInsets.all(16),
                              child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(ticket.message))),
                          ...ticket.replies.map((reply) => ListTile(
                              leading: Icon(reply.senderType == 'ADMIN'
                                  ? Icons.support_agent
                                  : Icons.person),
                              title: Text(reply.message),
                              subtitle: Text(reply.senderType == 'ADMIN'
                                  ? 'Support'
                                  : 'You')))
                        ]))),
                if (tickets.isEmpty)
                  const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: Text('No support tickets yet.'))),
              ]))));
}
