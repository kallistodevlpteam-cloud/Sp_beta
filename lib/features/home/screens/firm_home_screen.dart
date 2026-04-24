import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../widgets/firm_home_header.dart';
import '../widgets/search_bar.dart';
import '../widgets/hive_services.dart';
import '../widgets/project_card.dart';
import '../widgets/action_required_card.dart';
import '../widgets/recent_activity_item.dart';
import '../widgets/app_drawer.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../widgets/service_area_banner.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/project_provider.dart';
import '../../../core/models/project_model.dart';

class FirmHomeScreen extends StatefulWidget {
  const FirmHomeScreen({super.key});

  @override
  State<FirmHomeScreen> createState() => _FirmHomeScreenState();
}

class _FirmHomeScreenState extends State<FirmHomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _staggerCtrl;
  late AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _staggerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..forward();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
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

  Widget _buildMobile(BuildContext context) {
    final firmName = context.watch<AuthProvider>().user?.fullName ?? 'Creative Designs Ltd.';
    final profileData = context.watch<AuthProvider>().profileData;
    final location = profileData?['location'] ?? 'Kochi, Kerala';

    return Scaffold(
      backgroundColor: Colors.white,
      drawer: const AppDrawer(
        activeItem: 'Home',
        homeRoute: '/firm-home',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FirmHomeHeader(
                firmName: firmName,
                location: location,
              ),
              const HomeSearchBar(),
              const SizedBox(height: 16),
              _FadeSlide(
                ctrl: _staggerCtrl,
                delay: 0.0,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: ServiceAreaBanner(location: location),
                ),
              ),
              _FadeSlide(ctrl: _staggerCtrl, delay: 0.05, child: const HiveServicesSection()),

              _FadeSlide(ctrl: _staggerCtrl, delay: 0.10, child: _buildProjectsSection('Active Projects')),

              _FadeSlide(ctrl: _staggerCtrl, delay: 0.20, child: _buildSectionTitle('Firm Action Items')),
              _FadeSlide(ctrl: _staggerCtrl, delay: 0.20, child: _actionItems()),

              _FadeSlide(ctrl: _staggerCtrl, delay: 0.30, child: _buildSectionTitle('Organization Activity')),
              _FadeSlide(ctrl: _staggerCtrl, delay: 0.30, child: _recentActivityItems()),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDesktop(BuildContext context) {
    final firmName = context.watch<AuthProvider>().user?.fullName ?? 'Creative Designs Ltd.';
    final profileData = context.watch<AuthProvider>().profileData;
    final location = profileData?['location'] ?? 'Kochi, Kerala';

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: Row(
        children: [
          const AppDrawer(
            activeItem: 'Home',
            homeRoute: '/firm-home',
            isSidebar: true,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FirmHomeHeader(
                    firmName: firmName,
                    location: location,
                    isDesktop: true,
                  ),
                  const SizedBox(height: 10),
                  const HomeSearchBar(),
                  const SizedBox(height: 24),
                  _FadeSlide(ctrl: _staggerCtrl, delay: 0.0, child: ServiceAreaBanner(location: location)),
                  _FadeSlide(ctrl: _staggerCtrl, delay: 0.05, child: const HiveServicesSection()),

                  _FadeSlide(ctrl: _staggerCtrl, delay: 0.10, child: _buildProjectsSection('Active Projects', isDesktop: true)),

                  const SizedBox(height: 20),
                  _FadeSlide(ctrl: _staggerCtrl, delay: 0.18, child: _buildProjectsSection('Assigned Teams', isDesktop: true)),

                  const SizedBox(height: 30),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _FadeSlide(ctrl: _staggerCtrl, delay: 0.25, child: _buildSectionTitle('Firm Action Items')),
                            _FadeSlide(ctrl: _staggerCtrl, delay: 0.25, child: _actionItems()),
                          ],
                        ),
                      ),
                      const SizedBox(width: 30),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _FadeSlide(ctrl: _staggerCtrl, delay: 0.30, child: _buildSectionTitle('Organization Activity')),
                            _FadeSlide(ctrl: _staggerCtrl, delay: 0.30, child: _recentActivityItems()),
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

  // ═══════════════════════════════ PROJECTS ═══════════════════════════════════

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
                    child: const CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Color(0xFF421D5E),
                    ),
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
                        child: Transform.translate(
                          offset: Offset(30 * (1 - v), 0),
                          child: child,
                        ),
                      ),
                      child: ProjectCard(
                        projectId: p.id,
                        title: p.title,
                        subtitle: p.description.isNotEmpty ? p.description : p.status,
                        progress: p.progress / 100,
                        location: p.location,
                        dueDate: p.dueDate != null
                            ? DateFormat('dd MMM yyyy').format(p.dueDate!)
                            : 'No due date',
                        imageUrl: (p.imageUrl != null && p.imageUrl!.isNotEmpty)
                            ? p.imageUrl!
                            : 'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?q=80&w=2070&auto=format&fit=crop',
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

  // ═══════════════════════════════ EMPTY STATES ══════════════════════════════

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
              child: AnimatedBuilder(
                animation: _pulseCtrl,
                builder: (_, child) {
                  final pv = _pulseCtrl.value;
                  return Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color.lerp(const Color(0xFFF3E8FF), const Color(0xFFE9D5FF), pv)!,
                          const Color(0xFFF3E8FF),
                        ],
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF7C3AED).withOpacity(0.06 + 0.04 * pv),
                          blurRadius: 12 + 6 * pv,
                          spreadRadius: 1 * pv,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.business_rounded, size: 40, color: Color(0xFF421D5E)),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOut,
              builder: (_, v, child) => Opacity(
                opacity: v,
                child: Transform.translate(offset: Offset(0, 10 * (1 - v)), child: child),
              ),
              child: const Text(
                'No active projects',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1E293B),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOut,
              builder: (_, v, child) => Opacity(
                opacity: v,
                child: Transform.translate(offset: Offset(0, 8 * (1 - v)), child: child),
              ),
              child: const Text(
                'Create your first project to start managing\nyour firm\'s construction workflow.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8), height: 1.5),
              ),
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

  Widget _buildEmptyActionItemsState() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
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
                padding: const EdgeInsets.all(18),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFFFF7ED), Color(0xFFFFEDD5)],
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.task_alt_rounded, size: 36, color: Color(0xFFEA580C)),
              ),
            ),
            const SizedBox(height: 16),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOut,
              builder: (_, v, child) => Opacity(
                opacity: v,
                child: Transform.translate(offset: Offset(0, 10 * (1 - v)), child: child),
              ),
              child: const Text(
                'All clear!',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1E293B),
                ),
              ),
            ),
            const SizedBox(height: 6),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOut,
              builder: (_, v, child) => Opacity(
                opacity: v,
                child: Transform.translate(offset: Offset(0, 8 * (1 - v)), child: child),
              ),
              child: Text(
                'No pending action items.\nYou\'re all caught up!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.grey[400], height: 1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyActivityState() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _pulseCtrl,
              builder: (_, __) {
                final v = _pulseCtrl.value;
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    // Outer pulse ring
                    Container(
                      width: 78 + 12 * v,
                      height: 78 + 12 * v,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF3B82F6).withOpacity(0.08 * (1 - v)),
                          width: 2,
                        ),
                      ),
                    ),
                    // Icon container
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color.lerp(const Color(0xFFEFF6FF), const Color(0xFFDBEAFE), v)!,
                            const Color(0xFFEFF6FF),
                          ],
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF3B82F6).withOpacity(0.06 + 0.04 * v),
                            blurRadius: 12 + 6 * v,
                            spreadRadius: 1 * v,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.history_rounded, size: 28, color: Color(0xFF3B82F6)),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOut,
              builder: (_, v, child) => Opacity(
                opacity: v,
                child: Transform.translate(offset: Offset(0, 10 * (1 - v)), child: child),
              ),
              child: const Text(
                'No activity yet',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1E293B),
                ),
              ),
            ),
            const SizedBox(height: 6),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOut,
              builder: (_, v, child) => Opacity(
                opacity: v,
                child: Transform.translate(offset: Offset(0, 8 * (1 - v)), child: child),
              ),
              child: Text(
                'Recent organization activity\nwill appear here.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.grey[400], height: 1.5),
              ),
            ),
            const SizedBox(height: 16),
            // Animated shimmer placeholders
            ...List.generate(2, (i) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _ShimmerPlaceholder(delay: i * 200),
            )),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════ EXISTING WIDGETS ══════════════════════════

  Widget _actionItems() {
    // TODO: Wire to a Firestore action-items stream when available.
    // For now, show empty state placeholder. When action items data is
    // available from Firebase, replace this with a Consumer or StreamBuilder.
    return _buildEmptyActionItemsState();
  }

  Widget _recentActivityItems() {
    // TODO: Wire to a Firestore activity stream when available.
    // For now, show empty state. When activity data exists, replace with
    // a Consumer/StreamBuilder that shows RecentActivityItem widgets.
    return _buildEmptyActivityState();
  }

  Widget _buildSectionTitle(String title, {String? route}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
          TextButton(
            onPressed: route != null ? () => context.push(route) : () {},
            child: const Text(
              'Manage All',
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

/// Shimmer placeholder for empty lists
class _ShimmerPlaceholder extends StatefulWidget {
  final int delay;
  const _ShimmerPlaceholder({this.delay = 0});

  @override
  State<_ShimmerPlaceholder> createState() => _ShimmerPlaceholderState();
}

class _ShimmerPlaceholderState extends State<_ShimmerPlaceholder>
    with SingleTickerProviderStateMixin {
  late AnimationController _shimmer;

  @override
  void initState() {
    super.initState();
    _shimmer = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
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
