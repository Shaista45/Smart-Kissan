import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';

class _ChatMessage {
  final String text;
  final bool isUser;

  const _ChatMessage({required this.text, required this.isUser});
}

class ChatbotScreen extends StatefulWidget {
  final String? initialQuery;
  final String? diseaseContext;
  final bool voiceReady;

  const ChatbotScreen({
    super.key,
    this.initialQuery,
    this.diseaseContext,
    this.voiceReady = false,
  });

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [];

  @override
  void initState() {
    super.initState();
    final query = widget.initialQuery?.trim();
    if (query != null && query.isNotEmpty) {
      _messages.add(_ChatMessage(text: query, isUser: true));
      _messages.add(
        _ChatMessage(
          text: _buildContextualReply(query),
          isUser: false,
        ),
      );
    } else {
      final contextLabel = widget.diseaseContext;
      _messages.add(
        _ChatMessage(
          text: contextLabel != null && contextLabel.isNotEmpty
              ? 'Assalam-o-Alaikum! I am your AI Agronomist. Ask me anything about managing $contextLabel, spray schedules, or crop protection.'
              : 'Assalam-o-Alaikum! I am your AI Agronomist. Ask me about maize or sorghum diseases, fungicide dosages, irrigation, or weather timing.',
          isUser: false,
        ),
      );
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _buildContextualReply(String query) {
    final lower = query.toLowerCase();
    final disease = widget.diseaseContext ?? 'Northern Leaf Blight';

    if (lower.contains('mancozeb') || lower.contains('apply')) {
      return 'For $disease, mix 2g of Mancozeb 75% WP per liter of clean water. Spray evenly over upper and lower leaf surfaces early in the morning or late afternoon when wind is below 15 km/h. Repeat every 10–14 days and wear gloves and a mask.';
    }
    if (lower.contains('nearby') ||
        lower.contains('spread') ||
        lower.contains('dangerous')) {
      return 'Yes, $disease spores spread via wind and splashing rain across neighboring maize rows. Isolate heavily infected lower leaves, avoid overhead irrigation in the evening, and apply a protective spray to adjacent healthy border rows.';
    }
    if (lower.contains('organic') || lower.contains('neem')) {
      return 'As an organic option for $disease, mix 5ml of cold-pressed Neem Oil or Bacillus subtilis bio-fungicide per liter of water and apply every 7 days during cool hours to protect beneficial insects.';
    }
    return 'Regarding "$query" for $disease: inspect lower canopy leaves every 2–3 days, ensure proper field drainage, and maintain timely protective sprays (Mancozeb 75% WP at 2g/L or Neem Oil at 5ml/L) while rotating crops next season.';
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) {
      return;
    }

    setState(() {
      _messages.add(_ChatMessage(text: text, isUser: true));
      _messages.add(
        _ChatMessage(text: _buildContextualReply(text), isUser: false),
      );
    });
    _messageController.clear();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textDark,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Column(
          children: [
            const Text(
              'AI Agronomist',
              style: TextStyle(
                color: AppColors.textDark,
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
            if (widget.diseaseContext != null &&
                widget.diseaseContext!.isNotEmpty)
              Text(
                widget.diseaseContext!,
                style: const TextStyle(
                  color: AppColors.primaryOlive,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
      ),
      body: Column(
        children: [
          if (widget.voiceReady)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.creamWheat,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.mic, color: AppColors.primaryOlive, size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Voice assistant ready — tap a question or type below.',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryOlive,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) => _buildBubble(_messages[index]),
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: Colors.grey.shade200),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: InputDecoration(
                        hintText: 'Ask the AI Agronomist...',
                        hintStyle: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                        ),
                        filled: true,
                        fillColor: AppColors.backgroundLight,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: _sendMessage,
                    borderRadius: BorderRadius.circular(22),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        color: AppColors.textDark,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_upward,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBubble(_ChatMessage message) {
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        decoration: BoxDecoration(
          color: message.isUser ? AppColors.primaryOlive : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(message.isUser ? 16 : 4),
            bottomRight: Radius.circular(message.isUser ? 4 : 16),
          ),
          border: message.isUser
              ? null
              : Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!message.isUser) ...[
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.eco, size: 13, color: AppColors.primaryOlive),
                  SizedBox(width: 5),
                  Text(
                    'AI AGRONOMIST',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.6,
                      color: AppColors.primaryOlive,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
            ],
            Text(
              message.text,
              style: TextStyle(
                fontSize: 14,
                height: 1.45,
                color: message.isUser ? Colors.white : AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
