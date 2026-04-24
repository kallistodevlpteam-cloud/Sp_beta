import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../widgets/home_header.dart';
import '../widgets/search_bar.dart';
import '../widgets/hive_services.dart';
import '../widgets/project_card.dart';
import '../widgets/action_required_card.dart';
import '../widgets/recent_activity_item.dart';
import '../widgets/app_drawer.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../widgets/service_area_banner.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../core/providers/project_provider.dart';
import '../../../core/models/project_model.dart';
import 'package:intl/intl.dart';

class IndividualHomeScreen extends StatefulWidget {
  const IndividualHomeScreen({super.key});

  @override
  State<IndividualHomeScreen> createState() => _IndividualHomeScreenState();
}

class _IndividualHomeScreenState extends State<IndividualHomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _staggerCtrl;
  late AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _staggerCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1400),
    )..forward();
    _pulseCtrl = AnimationController(
      vsync: this, duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProjectProvider>().startListening();
    });
  }

  @override
  void dispose() {
    _staggerCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobile: (context) => _buildMobile(context),
      desktop: (context) => _buildDesktop(context),
    );
  }

  // ═══════════════════════════════ MOBILE ═══════════════════════════════════

  Widget _buildMobile(BuildContext context) {
    final userName = context.watch<AuthProvider>().user?.fullName ?? 'User';
    return Scaffold(
      backgroundColor: Colors.white,
      drawer: const AppDrawer(
        activeItem: 'Home',
        homeRoute: '/individual-home',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeHeader(userName: userName, location: 'Kochi, Kerala'),
              const HomeSearchBar(),
              _FadeSlide(ctrl: _staggerCtrl, delay: 0.0, child: const HiveServicesSection()),
              _FadeSlide(ctrl: _staggerCtrl, delay: 0.05, child: _buildStatsRow()),
              _FadeSlide(ctrl: _staggerCtrl, delay: 0.10, child: _buildProjectsSection('Your Projects')),
              _FadeSlide(ctrl: _staggerCtrl, delay: 0.20, child: _buildNotificationsSection()),
              _FadeSlide(ctrl: _staggerCtrl, delay: 0.30, child: _buildSectionTitle('Action Required')),
              _FadeSlide(ctrl: _staggerCtrl, delay: 0.30, child: _actionItems()),
              _FadeSlide(ctrl: _staggerCtrl, delay: 0.40, child: _buildSectionTitle('Recent Activity')),
              _FadeSlide(ctrl: _staggerCtrl, delay: 0.40, child: _recentActivityItems()),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════ DESKTOP ══════════════════════════════════

  Widget _buildDesktop(BuildContext context) {
    final userName = context.watch<AuthProvider>().user?.fullName ?? 'User';
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: Row(
        children: [
          const AppDrawer(
            activeItem: 'Home',
            homeRoute: '/individual-home',
            isSidebar: true,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HomeHeader(userName: userName, location: 'Kochi, Kerala', isDesktop: true),
                  const SizedBox(height: 10),
                  const HomeSearchBar(),
                  const SizedBox(height: 30),
                  _FadeSlide(ctrl: _staggerCtrl, delay: 0.0, child: const ServiceAreaBanner(location: 'Kochi, Kerala')),
                  const SizedBox(height: 30),
                  _FadeSlide(ctrl: _staggerCtrl, delay: 0.05, child: const HiveServicesSection()),
                  const SizedBox(height: 12),
                  _FadeSlide(ctrl: _staggerCtrl, delay: 0.08, child: _buildStatsRow(isDesktop: true)),
                  const SizedBox(height: 12),
                  _FadeSlide(ctrl: _staggerCtrl, delay: 0.12, child: _buildProjectsSection('Your Projects', isDesktop: true)),
                  const SizedBox(height: 30),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _FadeSlide(ctrl: _staggerCtrl, delay: 0.20, child: _buildNotificationsSection(isDesktop: true)),
                            const SizedBox(height: 24),
                            _FadeSlide(ctrl: _staggerCtrl, delay: 0.30, child: _buildSectionTitle('Action Required')),
                            _FadeSlide(ctrl: _staggerCtrl, delay: 0.30, child: _actionItems()),
                          ],
                        ),
                      ),
                      const SizedBox(width: 32),
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _FadeSlide(ctrl: _staggerCtrl, delay: 0.25, child: _buildSectionTitle('Recent Activity')),
                            _FadeSlide(ctrl: _staggerCtrl, delay: 0.25, child: _recentActivityItems()),
                            _FadeSlide(ctrl: _staggerCtrl, delay: 0.35, child: _buildQuickLinks()),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 50),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════ STATS ROW ════════════════════════════════

  Widget _buildStatsRow({bool isDesktop = false}) {
    return Consumer<ProjectProvider>(
      builder: (context, pp, _) {
        final all = pp.projects;
        final active = all.where((p) => p.status == 'active' || p.status == 'in_progress').length;
        final completed = all.where((p) => p.status == 'completed').length;
        final planning = all.where((p) => p.status == 'planning').length;

        final stats = [
          {'icon': Icons.folder_outlined, 'label': 'Total Projects', 'value': '${all.length}', 'color': const Color(0xFF7B61FF)},
          {'icon': Icons.play_circle_outline, 'label': 'Active', 'value': '$active', 'color': const Color(0xFF10B981)},
          {'icon': Icons.check_circle_outline, 'label': 'Completed', 'value': '$completed', 'color': const Color(0xFF3B82F6)},
          {'icon': Icons.schedule_outlined, 'label': 'Planning', 'value': '$planning', 'color': const Color(0xFFEA580C)},
        ];

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isDesktop ? 4 : 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              mainAxisExtent: 90,
            ),
            itemCount: 4,
            itemBuilder: (_, i) {
              final s = stats[i];
              return _MiniStatCard(
                icon: s['icon'] as IconData,
                label: s['label'] as String,
                value: s['value'] as String,
                accentColor: s['color'] as Color,
                delay: i * 100,
              );
            },
          ),
        );
      },
    );
  }

  // ═══════════════════════════════ PROJECTS ═════════════════════════════════

  Widget _buildProjectsSection(String title, {bool isDesktop = false}) {
    return Consumer<ProjectProvider>(
      builder: (context, pp, _) {
        final projects = pp.projects;
        final isLoading = pp.isLoading;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle(title, route: '/projects'),
            if (isLoading)
              SizedBox(
                height: 200,
                child: Center(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 600),
                    builder: (_, v, child) => Opacity(opacity: v, child: child),
                    child: const CircularProgressIndicator(strokeWidth: 2.5, color: Color(0xFF421D5E)),
                  ),
                ),
              )
            else if (projects.isEmpty)
              _buildEmptyProjectsState()
            else
              SizedBox(
                height: 310,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  physics: const BouncingScrollPhysics(),
                  itemCount: projects.length,
                  itemBuilder: (_, i) {
                    final p = projects[i];
                    return TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: Duration(milliseconds: 500 + i * 120),
                      curve: Curves.easeOutCubic,
                      builder: (_, v, child) => Opacity(
                        opacity: v,
                        child: Transform.translate(offset: Offset(30 * (1 - v), 0), child: child),
                      ),
                      child: ProjectCard(
                        projectId: p.id,
                        title: p.title,
                        subtitle: p.description.isNotEmpty ? p.description : p.status,
                        progress: p.progress / 100,
                        location: p.location,
                        dueDate: p.dueDate != null ? DateFormat('dd MMM yyyy').format(p.dueDate!) : 'No due date',
                        imageUrl: (p.imageUrl != null && p.imageUrl!.isNotEmpty)
                            ? p.imageUrl!
                            : 'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?q=80&w=2070&auto=format&fit=crop',
                        isCompleted: p.status == 'completed',
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyProjectsState() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.8, end: 1),
              duration: const Duration(milliseconds: 1000),
              curve: Curves.easeOutBack,
              builder: (_, v, child) => Transform.scale(scale: v, child: child),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [Color(0xFFF3E8FF), Color(0xFFE9D5FF)]),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.architecture_rounded, size: 40, color: Color(0xFF421D5E)),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'No projects yet',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF1E293B)),
            ),
            const SizedBox(height: 8),
            const Text(
              'Create your first project to start managing\nyour construction workflow.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8), height: 1.5),
            ),
            const SizedBox(height: 24),
            _AnimatedButton(
              label: 'Create Project',
              icon: Icons.add,
              onTap: () => context.push('/projects'),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════ NOTIFICATIONS ════════════════════════════

  Widget _buildNotificationsSection({bool isDesktop = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Notifications', route: '/notifications'),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFF1F5F9)),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Animated bell with pulse ring
                AnimatedBuilder(
                  animation: _pulseCtrl,
                  builder: (_, __) {
                    final v = _pulseCtrl.value;
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        // Outer pulse ring
                        Container(
                          width: 88 + 16 * v,
                          height: 88 + 16 * v,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFF7C3AED).withOpacity(0.1 * (1 - v)),
                              width: 2,
                            ),
                          ),
                        ),
                        // Middle ring
                        Container(
                          width: 80 + 8 * v,
                          height: 80 + 8 * v,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFFF3E8FF).withOpacity(0.5),
                          ),
                        ),
                        // Icon container
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color.lerp(const Color(0xFFF3E8FF), const Color(0xFFE9D5FF), v)!,
                                const Color(0xFFF3E8FF),
                              ],
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF7C3AED).withOpacity(0.08 + 0.06 * v),
                                blurRadius: 16 + 8 * v,
                                spreadRadius: 2 * v,
                              ),
                            ],
                          ),
                          child: Transform.rotate(
                            angle: 0.05 * (v - 0.5),
                            child: const Icon(
                              Icons.notifications_none_rounded,
                              size: 32,
                              color: Color(0xFF421D5E),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOut,
                  builder: (_, v, child) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 10 * (1 - v)), child: child)),
                  child: Column(
                    children: [
                      const Text(
                        'All caught up!',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1E293B),
                          fontFamily: 'Manrope',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'You have no new notifications.\nWe\'ll notify you when something arrives.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[400],
                          height: 1.5,
                          fontFamily: 'Manrope',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // Animated shimmer placeholders
                ...List.generate(2, (i) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _ShimmerPlaceholder(delay: i * 200),
                )),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ═══════════════════════════════ QUICK LINKS ══════════════════════════════

  Widget _buildQuickLinks() {
    final links = [
      {'icon': Icons.shopping_bag_outlined, 'label': 'Kallisto Hub', 'route': '/kallisto-hub'},
      {'icon': Icons.work_outline, 'label': 'View Projects', 'route': '/projects'},
      {'icon': Icons.photo_library_outlined, 'label': 'Portfolio', 'route': '/portfolio'},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF1F5F9)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Quick Links', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, fontFamily: 'Manrope')),
            const SizedBox(height: 16),
            ...links.map((l) => _QuickLinkTile(
              icon: l['icon'] as IconData,
              label: l['label'] as String,
              onTap: () => context.push(l['route'] as String),
            )),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════ EXISTING WIDGETS ═════════════════════════

  Widget _actionItems() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          ActionRequiredCard(
            title: 'Client requested revision',
            subtitle: 'Skyline Heights',
            timestamp: '15 Feb 2025 · 10:30 AM',
            onDetailsTap: () {},
          ),
          ActionRequiredCard(
            title: 'Milestone approval pending',
            subtitle: 'Foundation quality check',
            timestamp: '16 Feb 2025 · 3:00 PM',
            onDetailsTap: () {},
          ),
          ActionRequiredCard(
            title: 'Payment verification needed',
            subtitle: 'Interior progress review',
            timestamp: '18 Feb 2025 · 11:00 AM',
            onDetailsTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _recentActivityItems() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: const [
          RecentActivityItem(
            svgPath: 'assets/images/icons/tick.svg',
            text: 'BOQ Approved - Skyline Heights',
            time: '2 hours ago',
          ),
          RecentActivityItem(
            svgPath: 'assets/images/icons/pin.svg',
            text: 'Site Visit Scheduled - Villa Azure',
            time: '5 hours ago',
          ),
          RecentActivityItem(
            svgPath: 'assets/images/icons/task.svg',
            text: 'Task Assigned - Electrical Work',
            time: 'Yesterday',
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, {bool showLiveIcon = false, String? route}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Manrope',
                  color: Colors.black,
                ),
              ),
              if (showLiveIcon) ...[
                const SizedBox(width: 8),
                const Icon(Icons.sensors_rounded, color: Colors.green, size: 18),
              ],
            ],
          ),
          TextButton(
            onPressed: route != null ? () => context.push(route) : () {},
            child: const Text(
              'View All',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF7B61FF),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//                      ANIMATION & COMPONENT WIDGETS
// ═══════════════════════════════════════════════════════════════════════════════

/// Staggered fade + slide-up animation wrapper
class _FadeSlide extends StatelessWidget {
  final AnimationController ctrl;
  final double delay;
  final Widget child;

  const _FadeSlide({required this.ctrl, required this.delay, required this.child});

  @override
  Widget build(BuildContext context) {
    final begin = delay.clamp(0.0, 0.9);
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
          offset: Offset(0, 20 * (1 - curved.value)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// Mini stat card with counting animation
class _MiniStatCard extends StatefulWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color accentColor;
  final int delay;

  const _MiniStatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.accentColor,
    required this.delay,
  });

  @override
  State<_MiniStatCard> createState() => _MiniStatCardState();
}

class _MiniStatCardState extends State<_MiniStatCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 500 + widget.delay),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => Opacity(
        opacity: v,
        child: Transform.scale(scale: 0.9 + 0.1 * v, child: child),
      ),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _hovered ? widget.accentColor.withOpacity(0.04) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _hovered ? widget.accentColor.withOpacity(0.2) : const Color(0xFFF1F5F9)),
            boxShadow: _hovered ? [
              BoxShadow(color: widget.accentColor.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, 4)),
            ] : null,
          ),
          child: Row(
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: widget.accentColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(widget.icon, size: 20, color: widget.accentColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TweenAnimationBuilder<int>(
                      tween: IntTween(begin: 0, end: int.tryParse(widget.value) ?? 0),
                      duration: Duration(milliseconds: 800 + widget.delay),
                      curve: Curves.easeOutCubic,
                      builder: (_, v, __) => Text(
                        '$v',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF1E293B)),
                      ),
                    ),
                    Text(
                      widget.label, 
                      style: TextStyle(fontSize: 11, color: Colors.grey[500], fontWeight: FontWeight.w500),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Animated button for CTAs
class _AnimatedButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _AnimatedButton({required this.label, required this.icon, required this.onTap});

  @override
  State<_AnimatedButton> createState() => _AnimatedButtonState();
}

class _AnimatedButtonState extends State<_AnimatedButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF1B1C1E),
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, size: 16, color: Colors.white),
              const SizedBox(width: 8),
              Text(widget.label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shimmer placeholder for empty notification list
class _ShimmerPlaceholder extends StatefulWidget {
  final int delay;
  const _ShimmerPlaceholder({this.delay = 0});

  @override
  State<_ShimmerPlaceholder> createState() => _ShimmerPlaceholderState();
}

class _ShimmerPlaceholderState extends State<_ShimmerPlaceholder> with SingleTickerProviderStateMixin {
  late AnimationController _shimmer;

  @override
  void initState() {
    super.initState();
    _shimmer = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))..repeat();
  }

  @override
  void dispose() {
    _shimmer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shimmer,
      builder: (_, __) {
        final v = _shimmer.value;
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFAFBFC),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFF1F5F9)),
          ),
          child: Row(
            children: [
              _block(36, 36, v, borderRadius: 8),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _block(double.infinity, 10, v),
                    const SizedBox(height: 6),
                    _block(100, 8, v),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _block(double width, double height, double v, {double borderRadius = 4}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: LinearGradient(
          begin: Alignment(-1.0 + 2.0 * v, 0),
          end: Alignment(1.0 + 2.0 * v, 0),
          colors: const [Color(0xFFF1F5F9), Color(0xFFE2E8F0), Color(0xFFF1F5F9)],
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
    );
  }
}

/// Quick link tile with hover
class _QuickLinkTile extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickLinkTile({required this.icon, required this.label, required this.onTap});

  @override
  State<_QuickLinkTile> createState() => _QuickLinkTileState();
}

class _QuickLinkTileState extends State<_QuickLinkTile> {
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
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: _hovered ? const Color(0xFFF8F4FF) : const Color(0xFFFAFBFC),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _hovered ? const Color(0xFFE9D5FF) : const Color(0xFFF1F5F9)),
          ),
          child: Row(
            children: [
              Icon(widget.icon, size: 18, color: const Color(0xFF421D5E)),
              const SizedBox(width: 12),
              Text(widget.label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF1E293B))),
              const Spacer(),
              Icon(Icons.chevron_right, size: 16, color: _hovered ? const Color(0xFF421D5E) : const Color(0xFFCBD5E1)),
            ],
          ),
        ),
      ),
    );
  }
}
