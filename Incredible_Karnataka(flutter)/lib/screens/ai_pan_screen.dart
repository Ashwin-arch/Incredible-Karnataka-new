import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../core/theme.dart';
import '../core/translations.dart';
import '../widgets/glass_card.dart';

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({required this.text, required this.isUser, required this.timestamp});
}

class AIPanScreen extends StatefulWidget {
  const AIPanScreen({super.key});

  @override
  State<AIPanScreen> createState() => _AIPanScreenState();
}

class _AIPanScreenState extends State<AIPanScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Welcome message
    _messages.add(ChatMessage(
      text: "Namaskara! 🙏 I'm Saavitri — your Karnataka cultural companion.\n\nI'm not just a trip planner. I'm here to help you experience Karnataka — its 2,500-year-old stories, forest secrets, ancient crafts, and flavours that can't be found on any menu.\n\nTell me — what draws you to Karnataka? Or just say \"surprise me\" and see what I share! 🌿",
      isUser: false,
      timestamp: DateTime.now(),
    ));
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true, timestamp: DateTime.now()));
      _isLoading = true;
      _messageController.clear();
    });
    _scrollToBottom();

    try {
      print("AI-CHAT: Sending message: $text");
      // Build history for the backend
      final history = _messages.take(_messages.length - 1).map((m) => {
        "role": m.isUser ? "user" : "model",
        "parts": [{"text": m.text}]
      }).toList();

      final response = await http.post(
        Uri.parse('http://localhost:3001/api/ai-chat'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "message": text,
          "history": history,
        }),
      ).timeout(const Duration(seconds: 30));

      print("AI-CHAT: Response status: ${response.statusCode}");
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("AI-CHAT: Response data received: ${data['text']?.substring(0, 30)}...");
        
        setState(() {
          _messages.add(ChatMessage(
            text: data['text'] ?? "I received an empty response from the AI.",
            isUser: false,
            timestamp: DateTime.now(),
          ));
        });
      } else {
        print("AI-CHAT: Error response: ${response.body}");
        setState(() {
          _messages.add(ChatMessage(
            text: "Ayyo! 🙏 It seems I'm having a bit of trouble reaching my knowledge right now. Please try again in a moment — Karnataka has so many stories to share and I don't want you to miss any!",
            isUser: false,
            timestamp: DateTime.now(),
          ));
        });
      }
    } catch (e) {
      print("AI-CHAT: Catch error: $e");
      setState(() {
        _messages.add(ChatMessage(
          text: "Kshamisi (Sorry)! 🌿 I seem to be momentarily disconnected. Please try again in a little while — I'll be right here, ready to explore Karnataka with you!",
          isUser: false,
          timestamp: DateTime.now(),
        ));
      });
    } finally {
      setState(() => _isLoading = false);
      _scrollToBottom();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      decoration: BoxDecoration(
        gradient: isDark ? AppColors.gradNocturnal : AppColors.gradMorning,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Row(
            children: [
              const Icon(LucideIcons.sparkles, color: AppColors.yellow, size: 20),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'SAAVITRI',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    'Your Karnataka Companion',
                    style: TextStyle(
                      fontWeight: FontWeight.w400,
                      fontSize: 10,
                      color: Theme.of(context).hintColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                itemCount: _messages.length,
                itemBuilder: (context, index) => _buildMessageBubble(_messages[index]),
              ),
            ),
            if (_messages.length == 1) _buildQuickActions(),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.only(bottom: 20),
                child: _TypingIndicator(),
              ),
            _buildInputBar(isDark),
            const SizedBox(height: 80), // Padding to keep it above the global bottom nav bar
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    final suggestions = [
      "Surprise me with a Karnataka fact",
      "What's the story behind Hampi?",
      "Plan a 3-day Coorg coffee experience",
      "Teach me about Yakshagana",
      "Best monsoon destinations in Karnataka",
      "What makes Channapatna toys unique?",
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Ask Saavitri:",
            style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 0.5),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: suggestions.map((s) => _buildActionChip(s)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildActionChip(String label) {
    return GestureDetector(
      onTap: () {
        _messageController.text = "Can you plan a $label?";
        _sendMessage();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.06),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1)),
        ),
        child: Text(
          label,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        child: GlassCard(
          padding: const EdgeInsets.all(16),
          borderRadius: 20,
          hasGoldLeak: !message.isUser,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message.text,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 15,
                  height: 1.4,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "${message.timestamp.hour}:${message.timestamp.minute.toString().padLeft(2, '0')}",
                style: TextStyle(color: Theme.of(context).hintColor, fontSize: 10),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputBar(bool isDark) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        borderRadius: 24,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _messageController,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                decoration: InputDecoration(
                  hintText: "Ask Saavitri anything about Karnataka...",
                  hintStyle: TextStyle(color: Theme.of(context).hintColor),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16),
                ),
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
            GestureDetector(
              onTap: _sendMessage,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: isDark ? AppColors.gradNocturnal : AppColors.gradRajyotsava, 
                  shape: BoxShape.circle,
                ),
                child: Icon(LucideIcons.send, color: isDark ? AppColors.yellow : Colors.white, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(LucideIcons.sparkles, color: AppColors.yellow, size: 16),
        const SizedBox(width: 8),
        Text("Saavitri is thinking...", style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12, fontStyle: FontStyle.italic)),
      ],
    );
  }
}
