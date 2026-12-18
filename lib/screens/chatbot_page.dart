import 'package:flutter/material.dart';
import '../theme.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:my_flutter_app/demo_mode.dart';
import 'workflow_shell.dart';

class ChatbotPage extends StatefulWidget {
  const ChatbotPage({super.key});

  @override
  State<ChatbotPage> createState() => _ChatbotPageState();
}

class _ChatbotPageState extends State<ChatbotPage> {
  static const _demoMode = kResquatoDemoMode;

  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _messages = [];
  final String _apiKey = const String.fromEnvironment(
    'GOOGLE_API_KEY',
    defaultValue: '',
  );
  final String _model = 'gemini-1.5-flash';
  bool _isResponding = false;

  static const _quickPrompts = [
    'My battery is dead',
    'I need fuel',
    'I need a tow',
  ];

  String _offlineAnswer(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('fuel') ||
        lower.contains('petrol') ||
        lower.contains('diesel')) {
      return 'Offline guidance: share your fuel type, quantity and exact landmark in Fuel Delivery. Keep the vehicle parked safely, switch on hazard lights if traffic is nearby, and avoid ignition sources while waiting.';
    }
    if (lower.contains('tow') ||
        lower.contains('breakdown') ||
        lower.contains('battery') ||
        lower.contains('tyre') ||
        lower.contains('tire')) {
      return 'Offline guidance: move to a safe shoulder if possible, switch on hazard lights, then use Roadside with the correct vehicle type and problem category so the assistance team brings the right equipment.';
    }
    if (lower.contains('service') ||
        lower.contains('brake') ||
        lower.contains('oil')) {
      return 'Offline guidance: use Booking for non-emergency service. Choose the service type, time window and access location; use Roadside instead if the vehicle is unsafe to drive.';
    }
    return 'Offline guidance: describe the vehicle symptoms, warning lights and whether the vehicle still starts. If the vehicle is in a dangerous position, prioritize safety before completing a digital request.';
  }

  void _scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
      );
    });
  }

  void _addMessage(String sender, String text) {
    setState(() {
      _messages.add({
        'sender': sender,
        'text': text,
        'timestamp': DateTime.now(),
      });
    });
    _scrollToLatest();
  }

  Future<void> _sendMessage(String message) async {
    final clean = message.trim();
    if (clean.isEmpty || _isResponding) return;

    HapticFeedback.selectionClick();
    _messageController.clear();
    _addMessage('user', clean);
    setState(() {
      _isResponding = true;
    });

    if (_demoMode || _apiKey.isEmpty) {
      await Future.delayed(const Duration(milliseconds: 520));
      if (!mounted) return;
      _addMessage('bot', _offlineAnswer(clean));
      setState(() {
        _isResponding = false;
      });
      return;
    }

    final url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent?key=$_apiKey',
    );
    const systemPrompt =
        'You are ResQAuto AI Support, a helpful assistant that only provides solutions for vehicle-related issues. '
        'Always prioritize understanding the user\'s vehicle problem, and provide mechanical or service guidance. '
        'Keep answers practical, calm and concise. Never answer non-vehicle questions.';
    final requestPayload = {
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': '$systemPrompt\n\nUser query: $clean'},
          ],
        },
      ],
    };

    try {
      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: json.encode(requestPayload),
          )
          .timeout(const Duration(seconds: 18));

      if (!mounted) return;
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final botText =
            data['candidates']?[0]?['content']?['parts']?[0]?['text'] ??
            'I could not produce a useful answer. Try describing the symptoms, warning lights and whether the vehicle starts.';
        _addMessage('bot', botText.toString());
      } else {
        _addMessage(
          'bot',
          'The assistant service is unavailable right now. ${_offlineAnswer(clean)}',
        );
      }
    } catch (_) {
      if (mounted) {
        _addMessage(
          'bot',
          'The assistant connection timed out or failed. ${_offlineAnswer(clean)}',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isResponding = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _messages.add({
      'sender': 'bot',
      'text':
          _demoMode
              ? 'I can help you choose the right rescue workflow. Demo mode uses offline guidance — no API key or network required.'
              : 'I can help you choose the right rescue workflow. If the vehicle is unsafe, move away from traffic before typing.',
      'timestamp': DateTime.now(),
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final width = size.width;
    final wide = width >= 760;
    final usesRail = width >= 760 || (width >= 620 && size.height < 520);
    final chromeHeight = usesRail ? 180.0 : 232.0;
    final conversationHeight =
        (size.height - chromeHeight).clamp(180.0, 540.0).toDouble();

    return Scaffold(
      body: ResqWorkflowShell(
        eyebrow: 'vehicle guidance',
        title: 'Get calm help before you dispatch.',
        subtitle:
            'Use quick prompts or describe the symptoms; offline guidance stays available even when the assistant service is unavailable.',
        icon: Icons.chat_bubble_outline,
        child: SizedBox(
          height: conversationHeight,
          child: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  itemCount: _messages.length,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  itemBuilder: (context, index) {
                    final message = _messages[index];
                    final isUser = message['sender'] == 'user';
                    final timestamp =
                        message['timestamp'] is DateTime
                            ? message['timestamp'] as DateTime
                            : DateTime.now();
                    return Align(
                      alignment:
                          isUser ? Alignment.centerRight : Alignment.centerLeft,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: wide ? 460 : 310),
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 5),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isUser ? ResqColors.rescue : Colors.white,
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(16),
                              topRight: const Radius.circular(16),
                              bottomLeft:
                                  isUser
                                      ? const Radius.circular(16)
                                      : Radius.zero,
                              bottomRight:
                                  isUser
                                      ? Radius.zero
                                      : const Radius.circular(16),
                            ),
                            border:
                                isUser
                                    ? null
                                    : Border.all(
                                      color: const Color(0xFFE2D6C5),
                                    ),
                            boxShadow:
                                isUser
                                    ? null
                                    : const [
                                      BoxShadow(
                                        color: Color(0x0E000000),
                                        blurRadius: 8,
                                        offset: Offset(0, 3),
                                      ),
                                    ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                message['text']!.toString(),
                                style: TextStyle(
                                  color: isUser ? Colors.white : ResqColors.ink,
                                  fontSize: 13,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                '${isUser ? 'you' : 'guidance'} · ${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}',
                                style: TextStyle(
                                  fontSize: 10,
                                  color:
                                      isUser
                                          ? const Color(0xDFFFFFFF)
                                          : ResqColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (_isResponding)
                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Preparing vehicle guidance…',
                        style: TextStyle(
                          color: ResqColors.muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  for (final prompt in _quickPrompts)
                    OutlinedButton(
                      onPressed:
                          _isResponding ? null : () => _sendMessage(prompt),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 11),
                        visualDensity: VisualDensity.compact,
                      ),
                      child: Text(prompt),
                    ),
                ],
              ),
              const SizedBox(height: 9),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: const InputDecoration(
                        hintText: 'Describe the vehicle problem…',
                        prefixIcon: Icon(Icons.chat_outlined),
                      ),
                      textInputAction: TextInputAction.send,
                      onSubmitted: _sendMessage,
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 48,
                    width: 48,
                    child: IconButton.filled(
                      tooltip: 'Send message',
                      icon: const Icon(Icons.send, size: 18),
                      onPressed:
                          _isResponding
                              ? null
                              : () => _sendMessage(_messageController.text),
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
}
