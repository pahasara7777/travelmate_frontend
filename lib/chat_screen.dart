// lib/chat_screen.dart
//
// The Chat Refinement screen — redesigned to feel like a real chat
// app (WhatsApp/iMessage style): full-screen conversation, rounded
// bubbles with tails, a bot avatar, animated typing dots, and quick
// suggestion chips to get started.
//
// The itinerary itself lives in a slide-up sheet (tap "Itinerary"
// in the header, or the button inside any update card) instead of
// splitting the screen — this keeps the chat full-size and easy
// to read.
//
// When the user taps the back arrow, this screen hands the final
// itinerary text back to whoever opened it (see itinerary_screen.dart).

import 'package:flutter/material.dart';
import 'api_service.dart';

class ChatRefineScreen extends StatefulWidget {
  final String itinerary;
  final int days;
  final String budget;
  final List<String> interests;
  final String travelWith;
  final String startingLocation;
  final List<WeatherDay> weatherData;

  const ChatRefineScreen({
    super.key,
    required this.itinerary,
    required this.days,
    required this.budget,
    required this.interests,
    required this.travelWith,
    required this.startingLocation,
    required this.weatherData,
  });

  @override
  State<ChatRefineScreen> createState() => _ChatRefineScreenState();
}

enum _BubbleKind { userText, assistantUpdate, assistantError }

class _ChatBubble {
  final _BubbleKind kind;
  final String text;
  final DateTime time;

  _ChatBubble({required this.kind, required this.text, required this.time});
}

class _ChatRefineScreenState extends State<ChatRefineScreen>
    with SingleTickerProviderStateMixin {
  static const _primary = Color(0xFF1A3C34);
  static const _chatBg = Color(0xFFF3F7F5);
  static const _errorBg = Color(0xFFFAECE7);
  static const _errorText = Color(0xFF712B13);

  late String _currentItinerary;
  bool _changed = false;
  bool _sending = false;

  final List<_ChatBubble> _bubbles = [];
  final List<ChatMessage> _apiMessages = [];
  final TextEditingController _controller = TextEditingController();
  final ScrollController _chatScrollController = ScrollController();
  late final AnimationController _dotsController;

  static const List<String> _suggestions = [
    'Remove the beaches',
    'Add a cooking class',
    'Make it more relaxed',
    'Swap day 2 activities',
  ];

  @override
  void initState() {
    super.initState();
    _currentItinerary = widget.itinerary;
    _dotsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _dotsController.dispose();
    _controller.dispose();
    _chatScrollController.dispose();
    super.dispose();
  }

  // Same day-splitting logic used in itinerary_screen.dart.
  List<Map<String, String>> _parseDays(String text) {
    List<Map<String, String>> result = [];
    final regex = RegExp(
      r'\*{0,2}DAY\s+(\d+)\s*:\s*\*{0,2}',
      caseSensitive: false,
    );
    final matches = regex.allMatches(text).toList();

    if (matches.isEmpty) {
      result.add({'title': 'Day 1', 'content': text});
      return result;
    }

    for (int i = 0; i < matches.length; i++) {
      final match = matches[i];
      final start = match.end;
      final end = i + 1 < matches.length ? matches[i + 1].start : text.length;
      final block = text.substring(start, end).trim();
      final lines = block.split('\n');
      final title = lines.first.trim();
      final content = lines.skip(1).join('\n').trim();
      result.add({
        'title': 'Day ${i + 1}: $title',
        'content': content.isNotEmpty ? content : block,
      });
    }
    return result;
  }

  String _formatTime(DateTime t) {
    final hour = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final minute = t.minute.toString().padLeft(2, '0');
    final period = t.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  Future<void> _sendMessage({String? presetText}) async {
    final text = (presetText ?? _controller.text).trim();
    if (text.isEmpty || _sending) return;

    setState(() {
      _bubbles.add(
        _ChatBubble(
          kind: _BubbleKind.userText,
          text: text,
          time: DateTime.now(),
        ),
      );
      _apiMessages.add(ChatMessage(role: 'user', content: text));
      _sending = true;
      _controller.clear();
    });
    _scrollToBottom();

    final result = await ApiService.refineItinerary(
      days: widget.days,
      budget: widget.budget,
      interests: widget.interests,
      travelWith: widget.travelWith,
      startingLocation: widget.startingLocation,
      currentItinerary: _currentItinerary,
      messages: _apiMessages,
    );

    if (!mounted) return;

    setState(() {
      _sending = false;
      if (result.startsWith('Error:')) {
        _bubbles.add(
          _ChatBubble(
            kind: _BubbleKind.assistantError,
            text: result,
            time: DateTime.now(),
          ),
        );
        if (_apiMessages.isNotEmpty) _apiMessages.removeLast();
      } else {
        _currentItinerary = result;
        _apiMessages.add(ChatMessage(role: 'assistant', content: result));
        _bubbles.add(
          _ChatBubble(
            kind: _BubbleKind.assistantUpdate,
            text: 'Applied: "$text"',
            time: DateTime.now(),
          ),
        );
        _changed = true;
      }
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chatScrollController.hasClients) {
        _chatScrollController.animateTo(
          _chatScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _goBack() {
    Navigator.pop(context, _changed ? _currentItinerary : null);
  }

  void _showItineraryPreview() {
    final daysList = _parseDays(_currentItinerary);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.75,
          minChildSize: 0.4,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return Column(
              children: [
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                  child: Row(
                    children: [
                      Icon(Icons.list_alt_rounded, color: _primary, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'Current Itinerary',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: _primary,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                    itemCount: daysList.length,
                    itemBuilder: (context, index) {
                      final day = daysList[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: _chatBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFEEEFF5)),
                        ),
                        child: ExpansionTile(
                          shape: const Border(),
                          tilePadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                          ),
                          title: Text(
                            day['title'] ?? '',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              color: _primary,
                            ),
                          ),
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  day['content'] ?? '',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    height: 1.5,
                                    color: Color(0xFF444455),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _avatar() {
    return Container(
      width: 28,
      height: 28,
      decoration: const BoxDecoration(color: _primary, shape: BoxShape.circle),
      child: const Icon(
        Icons.auto_awesome_rounded,
        color: Colors.white,
        size: 14,
      ),
    );
  }

  Widget _buildUserBubble(_ChatBubble bubble) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: _primary,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(18),
                      topRight: Radius.circular(18),
                      bottomLeft: Radius.circular(18),
                      bottomRight: Radius.circular(4),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _primary.withOpacity(0.18),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Text(
                    bubble.text,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      height: 1.35,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Text(
                    _formatTime(bubble.time),
                    style: TextStyle(color: Colors.grey[400], fontSize: 10),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBubble(_ChatBubble bubble) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _avatar(),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 11,
                  ),
                  decoration: const BoxDecoration(
                    color: _errorBg,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(4),
                      topRight: Radius.circular(18),
                      bottomLeft: Radius.circular(18),
                      bottomRight: Radius.circular(18),
                    ),
                  ),
                  child: Text(
                    bubble.text,
                    style: const TextStyle(
                      color: _errorText,
                      fontSize: 14,
                      height: 1.35,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatTime(bubble.time),
                  style: TextStyle(color: Colors.grey[400], fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpdateCard(_ChatBubble bubble) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _avatar(),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(4),
                      topRight: Radius.circular(18),
                      bottomLeft: Radius.circular(18),
                      bottomRight: Radius.circular(18),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE1F5EE),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              color: Color(0xFF1D9E75),
                              size: 16,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Itinerary updated',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              color: _primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        bubble.text,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF555566),
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: _showItineraryPreview,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0F7F4),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.list_alt_rounded,
                                size: 15,
                                color: _primary,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'View full itinerary',
                                style: TextStyle(
                                  color: _primary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatTime(bubble.time),
                  style: TextStyle(color: Colors.grey[400], fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypingBubble() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _avatar(),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(18),
                bottomRight: Radius.circular(18),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: AnimatedBuilder(
              animation: _dotsController,
              builder: (context, child) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(3, (i) {
                    final t = (_dotsController.value + i * 0.25) % 1.0;
                    final bounce = (1 - (t - 0.5).abs() * 2).clamp(0.0, 1.0);
                    final scale = 0.6 + 0.5 * bounce;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Transform.scale(
                        scale: scale,
                        child: Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: _primary.withOpacity(0.6),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    );
                  }),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                color: Color(0xFFE1F5EE),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                color: _primary,
                size: 28,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Ask me to change anything',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: _primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "I'll update your itinerary instantly",
              style: TextStyle(color: Colors.grey[500], fontSize: 13),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: _suggestions.map((s) {
                return GestureDetector(
                  onTap: () => _sendMessage(presetText: s),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFD0EBE0)),
                    ),
                    child: Text(
                      s,
                      style: const TextStyle(
                        color: _primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: EdgeInsets.fromLTRB(
        12,
        10,
        12,
        MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: _chatBg,
                borderRadius: BorderRadius.circular(24),
              ),
              child: TextField(
                controller: _controller,
                enabled: !_sending,
                minLines: 1,
                maxLines: 4,
                style: const TextStyle(fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Ask for a change...',
                  hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                ),
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _sending ? null : () => _sendMessage(),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: _sending ? Colors.grey[300] : _primary,
                shape: BoxShape.circle,
                boxShadow: _sending
                    ? []
                    : [
                        BoxShadow(
                          color: _primary.withOpacity(0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
              ),
              child: const Icon(
                Icons.arrow_upward_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _chatBg,
      appBar: AppBar(
        backgroundColor: _primary,
        elevation: 0,
        titleSpacing: 0,
        leading: GestureDetector(
          onTap: _goBack,
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.arrow_back_ios_rounded,
              color: Colors.white,
              size: 18,
            ),
          ),
        ),
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Refine with AI',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Color(0xFF4ADE80),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Online',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        actions: [
          GestureDetector(
            onTap: _showItineraryPreview,
            child: Container(
              margin: const EdgeInsets.all(8),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.list_alt_rounded, color: Colors.white, size: 16),
                  SizedBox(width: 4),
                  Text(
                    'Itinerary',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _bubbles.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    controller: _chatScrollController,
                    padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
                    itemCount: _bubbles.length + (_sending ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _bubbles.length) {
                        return _buildTypingBubble();
                      }
                      final bubble = _bubbles[index];
                      switch (bubble.kind) {
                        case _BubbleKind.userText:
                          return _buildUserBubble(bubble);
                        case _BubbleKind.assistantUpdate:
                          return _buildUpdateCard(bubble);
                        case _BubbleKind.assistantError:
                          return _buildErrorBubble(bubble);
                      }
                    },
                  ),
          ),
          _buildInputBar(),
        ],
      ),
    );
  }
}
