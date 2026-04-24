import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class AppTopBar extends StatelessWidget {
  final String? location; // kept for back-compat but ignored — reads from AuthProvider
  final String? profileImageUrl;
  final bool isDesktop;
  final VoidCallback? onMenuPressed;

  const AppTopBar({
    super.key,
    this.location,
    this.profileImageUrl,
    this.isDesktop = false,
    this.onMenuPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: isDesktop
          ? const EdgeInsets.fromLTRB(40, 20, 40, 20)
          : const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (!isDesktop)
            IconButton(
              onPressed: onMenuPressed ?? () => Scaffold.of(context).openDrawer(),
              icon: const Icon(Icons.menu, color: Colors.black, size: 24),
            ),
          if (isDesktop) const SizedBox(width: 24),
          _locationSelector(context),
          _actions(context),
        ],
      ),
    );
  }

  Widget _locationSelector(BuildContext context) {
    final profile = context.watch<AuthProvider>().profileData;
    // Try common address keys across all role schemas
    final address = profile?['address'] as String? ??
        profile?['location'] as String? ??
        location ??
        'Set location';

    // Show only first two comma-separated parts (city, state) to keep it short
    final parts = address.split(',');
    final displayText = parts.length >= 2
        ? '${parts[0].trim()}, ${parts[1].trim()}'
        : parts[0].trim();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.location_on, size: 18, color: Color(0xFF7B61FF)),
        const SizedBox(width: 4),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 180),
          child: Text(
            displayText,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Colors.black,
              fontFamily: 'Manrope',
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
        Icon(Icons.arrow_drop_down, size: 20, color: Colors.grey[700]),
      ],
    );
  }

  Widget _actions(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;
    final fullName = user?.fullName ?? 'User Profile';
    final role = user?.role ?? 'User';
    final displayRole = role.replaceAll('_', ' ').toLowerCase().replaceAllMapped(
      RegExp(r'^\w|\s\w'), (match) => match.group(0)!.toUpperCase()
    );
    
    // Fallback to avatar if not provided via props
    final avatar = profileImageUrl ?? user?.avatarUrl;

    return Row(
      children: [
        const _AnimatedNotificationBell(),
        const SizedBox(width: 12),
        PopupMenuButton<String>(
          offset: const Offset(0, 50),
          position: PopupMenuPosition.under,
          elevation: 10,
          shadowColor: Colors.black12,
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Row(
            children: [
              _AnimatedAvatar(avatarUrl: avatar),
              if (isDesktop) ...[
                const SizedBox(width: 6),
                const Icon(Icons.keyboard_arrow_down, size: 18, color: Color(0xFF64748B)),
              ],
            ],
          ),
          onSelected: (value) async {
            if (value == 'My Profile') {
              context.push('/profile');
            } else if (value == 'Logout') {
              if (context.mounted) {
                await context.read<AuthProvider>().logout();
                if (context.mounted) context.go('/login');
              }
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              enabled: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: const Color(0xFFF1F5F9),
                      backgroundImage: avatar != null ? NetworkImage(avatar) : null,
                      child: avatar == null ? const Icon(Icons.person_rounded, color: Color(0xFF64748B)) : null,
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fullName,
                          style: const TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),
                        Text(
                          displayRole,
                          style: const TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const PopupMenuDivider(),
            _buildMenuItem(Icons.person_outline, 'My Profile'),
            _buildMenuItem(Icons.help_outline, 'Help & Support'),
            const PopupMenuDivider(),
            _buildMenuItem(Icons.logout, 'Logout', isDestructive: true),
          ],
        ),
      ],
    );
  }

  PopupMenuItem<String> _buildMenuItem(IconData icon, String label, {bool isDestructive = false}) {
    return PopupMenuItem<String>(
      value: label,
      child: Row(
        children: [
          Icon(icon, size: 20, color: isDestructive ? const Color(0xFFEF4444) : const Color(0xFF64748B)),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isDestructive ? const Color(0xFFEF4444) : Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedNotificationBell extends StatefulWidget {
  const _AnimatedNotificationBell();

  @override
  State<_AnimatedNotificationBell> createState() => _AnimatedNotificationBellState();
}

class _AnimatedNotificationBellState extends State<_AnimatedNotificationBell> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _animation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.15).chain(CurveTween(curve: Curves.easeOut)), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 0.15, end: -0.15).chain(CurveTween(curve: Curves.easeInOut)), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -0.15, end: 0.1).chain(CurveTween(curve: Curves.easeInOut)), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 0.1, end: -0.1).chain(CurveTween(curve: Curves.easeInOut)), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -0.1, end: 0.0).chain(CurveTween(curve: Curves.easeIn)), weight: 1),
      TweenSequenceItem(tween: ConstantTween(0.0), weight: 10), // pause between wiggles
    ]).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/notifications'),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          height: 42,
          width: 42,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFF1F5F9)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedBuilder(
                animation: _animation,
                builder: (context, child) {
                  return Transform.rotate(
                    angle: _animation.value,
                    alignment: Alignment.topCenter,
                    child: const Icon(Icons.notifications_none_outlined, size: 22, color: Colors.black),
                  );
                },
              ),
              Positioned(
                right: 11,
                top: 11,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.5, end: 1.0),
                  duration: const Duration(seconds: 1),
                  curve: Curves.elasticOut,
                  builder: (context, value, child) {
                    return Transform.scale(
                      scale: value,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEF4444),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnimatedAvatar extends StatefulWidget {
  final String? avatarUrl;
  const _AnimatedAvatar({this.avatarUrl});

  @override
  State<_AnimatedAvatar> createState() => _AnimatedAvatarState();
}

class _AnimatedAvatarState extends State<_AnimatedAvatar> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 0.98, end: 1.04).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF421D5E).withOpacity(_controller.value * 0.15),
                  blurRadius: 8,
                  spreadRadius: _controller.value * 2,
                ),
              ],
            ),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: const Color(0xFFF1F5F9),
              backgroundImage: widget.avatarUrl != null ? NetworkImage(widget.avatarUrl!) : null,
              child: widget.avatarUrl == null ? const Icon(Icons.person_rounded, color: Color(0xFF64748B)) : null,
            ),
          ),
        );
      },
    );
  }
}
