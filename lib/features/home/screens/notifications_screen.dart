import 'package:flutter/material.dart';
import '../../home/widgets/role_drawer.dart';
import 'dart:math' as math;

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen>
    with TickerProviderStateMixin {
  late AnimationController _bellCtrl;
  late AnimationController _staggerCtrl;
  late AnimationController _shimmerCtrl;
  String _activeTab = 'All';

  @override
  void initState() {
    super.initState();
    _bellCtrl = AnimationController(
      vsync: this, duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _staggerCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1200),
    )..forward();
    _shimmerCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1600),
    )..repeat();
  }

  @override
  void dispose() {
    _bellCtrl.dispose();
    _staggerCtrl.dispose();
    _shimmerCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = constraints.maxWidth > 900;
        return Scaffold(
          backgroundColor: const Color(0xFFFAFAFA),
          drawer: isDesktop ? null : RoleDrawer.of(context, activeItem: 'Notifications'),
          body: Row(
            children: [
              if (isDesktop)
                RoleDrawer.sidebar(context, activeItem: 'Notifications'),
              Expanded(
                child: Column(
                  children: [
                    // Top bar
                    Container(
                      color: Colors.white,
                      padding: EdgeInsets.fromLTRB(isDesktop ? 32 : 16, 12, isDesktop ? 32 : 16, 12),
                      child: SafeArea(
                        bottom: false,
                        child: Row(
                          children: [
                            if (!isDesktop)
                              Builder(
                                builder: (ctx) => IconButton(
                                  icon: const Icon(Icons.menu, color: Colors.black),
                                  onPressed: () => Scaffold.of(ctx).openDrawer(),
                                ),
                              ),
                            const SizedBox(width: 8),
                            const Text(
                              'Notifications',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                fontFamily: 'Manrope',
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Badge
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3E8FF),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                '0',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF421D5E),
                                ),
                              ),
                            ),
                            const Spacer(),
                            // Mark all read button
                            _HoverButton(
                              label: 'Mark all read',
                              icon: Icons.done_all_rounded,
                              onTap: () {},
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 1, color: Color(0xFFF1F5F9)),
                    // Tab filters
                    Container(
                      color: Colors.white,
                      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 32 : 16, vertical: 12),
                      child: Row(
                        children: ['All', 'Unread', 'Projects', 'System'].map((tab) {
                          final active = _activeTab == tab;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: GestureDetector(
                              onTap: () => setState(() => _activeTab = tab),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: active ? const Color(0xFF1E293B) : const Color(0xFFF8F9FA),
                                  borderRadius: BorderRadius.circular(20),
                                  border: active ? null : Border.all(color: const Color(0xFFE2E8F0)),
                                ),
                                child: Text(
                                  tab,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: active ? Colors.white : const Color(0xFF64748B),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const Divider(height: 1, color: Color(0xFFF1F5F9)),
                    // Content
                    Expanded(
                      child: _buildEmptyNotifications(isDesktop),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyNotifications(bool isDesktop) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 40 : 20, vertical: 20),
      child: Column(
        children: [
          const SizedBox(height: 20),
          // Shimmer notification skeleton cards
          ...List.generate(3, (i) => _FadeSlide(
            ctrl: _staggerCtrl,
            delay: i * 0.08,
            child: _NotificationSkeletonCard(shimmerCtrl: _shimmerCtrl, index: i),
          )),
          const SizedBox(height: 40),
          // Main empty state
          _FadeSlide(
            ctrl: _staggerCtrl,
            delay: 0.3,
            child: _buildEmptyStateCenter(),
          ),
          const SizedBox(height: 40),
          // Shimmer skeletons below
          ...List.generate(2, (i) => _FadeSlide(
            ctrl: _staggerCtrl,
            delay: 0.4 + i * 0.08,
            child: _NotificationSkeletonCard(shimmerCtrl: _shimmerCtrl, index: 3 + i),
          )),
          const SizedBox(height: 60),
        ],
      ),
    );
  }

  Widget _buildEmptyStateCenter() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Animated bell with concentric pulse rings
          AnimatedBuilder(
            animation: _bellCtrl,
            builder: (_, __) {
              final v = _bellCtrl.value;
              return SizedBox(
                width: 140, height: 140,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Ring 3 (outermost)
                    _PulseRing(size: 140, opacity: 0.04 * (1 - v), borderWidth: 1),
                    // Ring 2
                    _PulseRing(size: 110 + 10 * v, opacity: 0.06 * (1 - v * 0.5), borderWidth: 1.5),
                    // Ring 1
                    _PulseRing(size: 90 + 6 * v, opacity: 0.1 * (1 - v * 0.3), borderWidth: 2),
                    // Gradient circle background
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color.lerp(const Color(0xFFF3E8FF), const Color(0xFFEDE9FE), v)!,
                            const Color(0xFFE9D5FF),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF7C3AED).withOpacity(0.08 + 0.06 * v),
                            blurRadius: 20 + 10 * v,
                            spreadRadius: 2 + 4 * v,
                          ),
                        ],
                      ),
                      child: Transform.rotate(
                        angle: 0.12 * math.sin(v * math.pi * 2),
                        child: const Icon(
                          Icons.notifications_none_rounded,
                          size: 36,
                          color: Color(0xFF421D5E),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 32),
          // Badge label
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutBack,
            builder: (_, v, child) => Transform.scale(scale: v, child: child),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF10B981).withOpacity(0.2)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6, height: 6,
                    decoration: const BoxDecoration(color: Color(0xFF10B981), shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'ALL CAUGHT UP',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                      color: Color(0xFF10B981),
                      fontFamily: 'Manrope',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'No new notifications',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1E293B),
              fontFamily: 'Manrope',
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'When you receive project updates, approvals,\nor messages they\'ll show up here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[400],
              height: 1.6,
              fontFamily: 'Manrope',
            ),
          ),
          const SizedBox(height: 32),
          // Feature hints
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _FeatureChip(icon: Icons.check_circle_outline, label: 'Approvals'),
              const SizedBox(width: 10),
              _FeatureChip(icon: Icons.chat_bubble_outline, label: 'Messages'),
              const SizedBox(width: 10),
              _FeatureChip(icon: Icons.update, label: 'Updates'),
            ],
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//                           COMPONENT WIDGETS
// ═══════════════════════════════════════════════════════════════════════════════

class _PulseRing extends StatelessWidget {
  final double size;
  final double opacity;
  final double borderWidth;

  const _PulseRing({required this.size, required this.opacity, required this.borderWidth});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0xFF7C3AED).withOpacity(opacity),
          width: borderWidth,
        ),
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _FeatureChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFF94A3B8)),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF64748B))),
        ],
      ),
    );
  }
}

class _HoverButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _HoverButton({required this.label, required this.icon, required this.onTap});

  @override
  State<_HoverButton> createState() => _HoverButtonState();
}

class _HoverButtonState extends State<_HoverButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: _hovered ? const Color(0xFFF8F4FF) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: _hovered ? const Color(0xFFE9D5FF) : const Color(0xFFE2E8F0)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, size: 16, color: _hovered ? const Color(0xFF421D5E) : const Color(0xFF64748B)),
              const SizedBox(width: 6),
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _hovered ? const Color(0xFF421D5E) : const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Staggered fade + slide-up animation wrapper
class _FadeSlide extends StatelessWidget {
  final AnimationController ctrl;
  final double delay;
  final Widget child;

  const _FadeSlide({required this.ctrl, required this.delay, required this.child});

  @override
  Widget build(BuildContext context) {
    final begin = delay.clamp(0.0, 0.85);
    final end = (delay + 0.3).clamp(0.0, 1.0);
    final curved = CurvedAnimation(
      parent: ctrl,
      curve: Interval(begin, end, curve: Curves.easeOutCubic),
    );
    return AnimatedBuilder(
      animation: curved,
      builder: (_, child) => Opacity(
        opacity: curved.value,
        child: Transform.translate(
          offset: Offset(0, 18 * (1 - curved.value)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// Notification skeleton card with shimmer effect
class _NotificationSkeletonCard extends StatelessWidget {
  final AnimationController shimmerCtrl;
  final int index;

  const _NotificationSkeletonCard({required this.shimmerCtrl, required this.index});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: shimmerCtrl,
      builder: (_, __) {
        final v = shimmerCtrl.value;
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFF1F5F9)),
          ),
          child: Row(
            children: [
              _shimmerBlock(44, 44, v, borderRadius: 10),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _shimmerBlock(double.infinity, 12, v),
                    const SizedBox(height: 8),
                    _shimmerBlock(index.isEven ? 160.0 : 120.0, 10, v),
                    const SizedBox(height: 6),
                    _shimmerBlock(80, 8, v),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _shimmerBlock(8, 8, v, borderRadius: 4),
            ],
          ),
        );
      },
    );
  }

  Widget _shimmerBlock(double width, double height, double v, {double borderRadius = 6}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: LinearGradient(
          begin: Alignment(-1.0 + 3.0 * v, 0),
          end: Alignment(1.0 + 3.0 * v, 0),
          colors: const [
            Color(0xFFF1F5F9),
            Color(0xFFE2E8F0),
            Color(0xFFF1F5F9),
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
    );
  }
}
