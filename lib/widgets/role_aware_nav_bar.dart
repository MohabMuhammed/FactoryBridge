import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../profile_data_store.dart';
import '../services/chat_unread_notifier.dart';
import '../services/safe_state_mixin.dart';

class RoleAwareNavBar extends StatefulWidget {
  final int selectedIndex;
  const RoleAwareNavBar({super.key, required this.selectedIndex});

  @override
  State<RoleAwareNavBar> createState() => _RoleAwareNavBarState();
}

class _RoleAwareNavBarState extends State<RoleAwareNavBar> with SafeStateMixin {
  static const List<String?> _assetIcons = [
    'assets/Home Icon.png',
    null,
    'assets/Chat Icon.png',
    'assets/Menu Icon.png',
  ];

  int _chatUnreadCount = 0;
  VoidCallback? _chatListener;

  bool get _isFactory =>
      UserProfileStore.instance.current?.userType == 'factory';

  @override
  void initState() {
    super.initState();
    _chatUnreadCount = ChatUnreadNotifier.instance.count.value;
    _chatListener = () {
      if (!mounted) return;
      safeSetState(() {
        _chatUnreadCount = ChatUnreadNotifier.instance.count.value;
      });
    };
    ChatUnreadNotifier.instance.count.addListener(_chatListener!);
    if (_chatUnreadCount == 0) {
      ChatUnreadNotifier.instance.refresh();
    }
  }

  @override
  void dispose() {
    if (_chatListener != null) {
      ChatUnreadNotifier.instance.count.removeListener(_chatListener!);
    }
    super.dispose();
  }

  Future<void> _refreshChatCount() async {
    try {
      await ChatUnreadNotifier.instance.refresh();
      if (!mounted) return;
      safeSetState(() {
        _chatUnreadCount = ChatUnreadNotifier.instance.count.value;
      });
    } catch (_) {
      // ignore errors, preserve existing count
    }
  }

  @override
  Widget build(BuildContext context) {
    const itemCount = 4;
    const bubbleSize = 48.0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cellWidth = constraints.maxWidth / itemCount;
          final bubbleLeft =
              cellWidth * (widget.selectedIndex + 0.5) - bubbleSize / 2;

          return Container(
            height: 70,
            decoration: BoxDecoration(
              color: AppColors.navyBlue,
              borderRadius: BorderRadius.circular(40),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              children: [
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 270),
                  curve: Curves.easeOutQuad,
                  left: bubbleLeft,
                  top: (70 - bubbleSize) / 2,
                  width: bubbleSize,
                  height: bubbleSize,
                  child: Container(
                    decoration: const BoxDecoration(
                      color: AppColors.accentBeige,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Row(
                  children: List.generate(itemCount, (index) {
                    final isSelected = widget.selectedIndex == index;
                    return Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _onTap(context, index),
                        child: SizedBox(
                          height: 70,
                          child: Center(
                            child: _buildIconWithBadge(index, isSelected),
                          ),
                        ),
                      ),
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

  Widget _buildIconWithBadge(int index, bool isSelected) {
    final icon = _buildIcon(index, isSelected);
    if (index != 2 || _chatUnreadCount == 0) return icon;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        icon,
        Positioned(
          right: -8,
          top: -8,
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(
              color: Colors.red,
              shape: BoxShape.circle,
            ),
            constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
            child: Text(
              '$_chatUnreadCount',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildIcon(int index, bool isSelected) {
    final asset = _assetIcons[index];
    final iconColor = isSelected
        ? AppColors.navyBlue
        : Colors.white.withValues(alpha: 0.65);
    final iconSize = index == 1 ? 30.0 : 24.0;

    if (asset == null) {
      return Icon(_fallbackIcon(index), size: iconSize, color: iconColor);
    }

    return ColorFiltered(
      colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
      child: Image.asset(
        asset,
        width: iconSize,
        height: iconSize,
        errorBuilder: (context, error, stack) =>
            Icon(_fallbackIcon(index), size: iconSize, color: iconColor),
      ),
    );
  }

  IconData _fallbackIcon(int index) {
    switch (index) {
      case 0:
        return Icons.home_outlined;
      case 1:
        return _isFactory
            ? Icons.dashboard_outlined
            : Icons.local_shipping_outlined;
      case 2:
        return Icons.chat_bubble_outline;
      case 3:
        return Icons.menu;
      default:
        return Icons.circle;
    }
  }

  void _onTap(BuildContext context, int index) {
    if (index == widget.selectedIndex) return;

    final isFactory = _isFactory;
    if (isFactory) {
      switch (index) {
        case 0:
          Navigator.pushReplacementNamed(context, '/factory-home');
          break;
        case 1:
          Navigator.pushReplacementNamed(context, '/factory-dashboard');
          break;
        case 2:
          Navigator.pushNamed(context, '/chat-list').then((_) {
            _refreshChatCount();
          });
          break;
        case 3:
          Navigator.pushNamed(context, '/settings');
          break;
      }
      return;
    }

    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, '/brand-home');
        break;
      case 1:
        Navigator.pushReplacementNamed(context, '/brand-orders');
        break;
      case 2:
        Navigator.pushNamed(context, '/chat-list').then((_) {
          _refreshChatCount();
        });
        break;
      case 3:
        Navigator.pushNamed(context, '/settings');
        break;
    }
  }
}
