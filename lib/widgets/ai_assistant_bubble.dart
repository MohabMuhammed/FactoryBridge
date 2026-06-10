import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import '../chat_screen.dart';
import '../constants/colors.dart';
import '../profile_data_store.dart';
import '../services/safe_state_mixin.dart';

class AiAssistantBubble extends StatefulWidget {
  const AiAssistantBubble({super.key});

  @override
  State<AiAssistantBubble> createState() => _AiAssistantBubbleState();
}

class _AiAssistantBubbleState extends State<AiAssistantBubble>
    with SafeStateMixin, SingleTickerProviderStateMixin {
  static bool _hasShownIntroMessage = false;
  bool _showIntroMessage = false;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    if (!_hasShownIntroMessage) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _hasShownIntroMessage = true;
        safeSetState(() {
          _showIntroMessage = true;
        });
        _hideTimer = Timer(const Duration(seconds: 5), () {
          if (!mounted) return;
          safeSetState(() {
            _showIntroMessage = false;
          });
        });
      });
    }
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  Future<String?> _getUserId() async {
    final token = UserProfileStore.instance.authToken;
    if (token == null || token.isEmpty) return null;

    final parts = token.split('.');
    if (parts.length != 3) return null;

    try {
      final payload = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      final map = jsonDecode(payload) as Map<String, dynamic>;
      return map['userId']?.toString();
    } catch (_) {
      return null;
    }
  }

  Future<void> _openAiChat() async {
    final userId = await _getUserId();
    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ChatScreen(userId: userId ?? '')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          AnimatedOpacity(
            opacity: _showIntroMessage ? 1 : 0,
            duration: const Duration(milliseconds: 300),
            child: AnimatedSlide(
              offset: _showIntroMessage ? Offset.zero : const Offset(0, 0.1),
              duration: const Duration(milliseconds: 300),
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Text(
                  'Hi, how can I assist you today?',
                  style: TextStyle(
                    fontFamily: 'Crimson',
                    fontSize: 13,
                    color: Color(0xFF2D3142),
                    height: 1.35,
                  ),
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: _openAiChat,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.navyBlue, Color(0xFF0D2A57)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.navyBlue.withValues(alpha: 0.35),
                    blurRadius: 28,
                    spreadRadius: 1,
                    offset: const Offset(0, 10),
                  ),
                  BoxShadow(
                    color: AppColors.navyBlue.withValues(alpha: 0.18),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(12),
              child: Image.asset(
                'assets/AI Assistant.png',
                width: 32,
                height: 32,
                fit: BoxFit.contain,
                color: AppColors.accentBeige,
                colorBlendMode: BlendMode.srcIn,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
