import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../home/widgets/role_drawer.dart';
import '../../../core/widgets/app_top_bar.dart';
import 'add_labor_screen.dart';
import 'labors_screen.dart';


class LaborDetailScreen extends StatelessWidget {
  final Map<String, dynamic> labor;

  const LaborDetailScreen({super.key, required this.labor});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = constraints.maxWidth > 1100;
        
        return Scaffold(
          backgroundColor: const Color(0xFFFAFAFA),
          drawer: isDesktop ? null : RoleDrawer.of(context, activeItem: 'Labors'),
          body: Row(
            children: [
              if (isDesktop)
                RoleDrawer.sidebar(context, activeItem: 'Labors'),
              Expanded(
                child: Column(
                  children: [
                    Builder(
                      builder: (innerContext) => AppTopBar(
                        location: 'Kochi, Kerala',
                        isDesktop: isDesktop,
                        onMenuPressed: isDesktop ? null : () {
                           Scaffold.of(innerContext).openDrawer();
                        },
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(
                          horizontal: isDesktop ? 40 : 20,
                          vertical: 24,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildHeader(context, isDesktop),
                            const SizedBox(height: 32),
                            if (isDesktop)
                              _buildDesktopLayout(context)
                            else
                              _buildMobileLayout(context),
                          ],
                        ),
                      ),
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

  // -- Helpers to pull data from the map --
  String get _name => labor['name'] ?? 'Unknown';
  String get _phone => labor['phone'] ?? '';
  String get _altPhone => labor['altPhone'] ?? '';
  String get _location => labor['location'] ?? 'N/A';
  String get _radius => labor['radius'] ?? 'N/A';
  String get _rate => labor['rate'] ?? 'N/A';
  String get _joinedYear => labor['joinedYear'] ?? '';
  String get _id => labor['id'] ?? '';
  bool get _isActive => labor['isActive'] ?? true;
  List<String> get _skills {
    final raw = labor['skills'];
    if (raw is List) return List<String>.from(raw);
    return [];
  }

  Widget _buildHeader(BuildContext context, bool isDesktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back, color: Color(0xFF1E293B)),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
            const SizedBox(width: 16),
            const Text(
              'Labor Details',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1E293B),
                fontFamily: 'Manrope',
              ),
            ),
            const Spacer(),
            // Edit button
            _AnimatedActionChip(
              icon: Icons.edit_outlined,
              label: 'Edit',
              onTap: () {
                final laborObj = Labor(
                  id: _id,
                  name: _name,
                  phone: _phone,
                  altPhone: _altPhone,
                  location: _location,
                  radius: _radius,
                  skills: _skills,
                  rate: _rate,
                  joinedYear: _joinedYear,
                  imageUrl: '',
                  isActive: _isActive,
                );
                AddLaborDialog.show(context, MediaQuery.of(context).size.width > 1024, labor: laborObj);
              },
            ),
          ],
        ),
        const Padding(
          padding: EdgeInsets.only(left: 40),
          child: Text(
            'Detailed profile and work insights',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF64748B),
              fontFamily: 'Manrope',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left Column
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _AnimatedSlideIn(delay: 0, child: _buildProfileCard()),
              const SizedBox(height: 24),
              _AnimatedSlideIn(delay: 100, child: _buildServicesCard()),
              const SizedBox(height: 32),
              _AnimatedSlideIn(delay: 200, child: _buildComingSoonSection(
                'Assigned Projects',
                Icons.work_outline_rounded,
                'Track project assignments, roles, and performance metrics.',
              )),
            ],
          ),
        ),
        const SizedBox(width: 32),
        // Right Column
        Expanded(
          flex: 1,
          child: Column(
            children: [
              _AnimatedSlideIn(delay: 100, child: _buildQuickStats()),
              const SizedBox(height: 24),
              _AnimatedSlideIn(delay: 200, child: _buildComingSoonCard(
                'Notes & Remarks',
                Icons.sticky_note_2_outlined,
                'Add observations and supervisor notes for this worker.',
              )),
              const SizedBox(height: 24),
              _AnimatedSlideIn(delay: 300, child: _buildComingSoonCard(
                'Activity Log',
                Icons.timeline_rounded,
                'Track wage updates, service additions, and attendance.',
              )),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return Column(
      children: [
        _AnimatedSlideIn(delay: 0, child: _buildProfileCard(isMobile: true)),
        const SizedBox(height: 24),
        _AnimatedSlideIn(delay: 100, child: _buildServicesCard(isMobile: true)),
        const SizedBox(height: 24),
        _AnimatedSlideIn(delay: 150, child: _buildQuickStats(isRow: true)),
        const SizedBox(height: 32),
        _AnimatedSlideIn(delay: 200, child: _buildComingSoonSection(
          'Assigned Projects',
          Icons.work_outline_rounded,
          'Track project assignments, roles, and performance metrics.',
        )),
        const SizedBox(height: 24),
        _AnimatedSlideIn(delay: 250, child: _buildComingSoonCard(
          'Notes & Remarks',
          Icons.sticky_note_2_outlined,
          'Add observations and supervisor notes for this worker.',
        )),
        const SizedBox(height: 24),
        _AnimatedSlideIn(delay: 300, child: _buildComingSoonCard(
          'Activity Log',
          Icons.timeline_rounded,
          'Track wage updates, service additions, and attendance.',
        )),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildProfileCard({bool isMobile = false}) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 20 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: isMobile ? 80 : 100,
                height: isMobile ? 80 : 100,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFF3E8FF), Color(0xFFE9D5FF)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    _name.isNotEmpty ? _name[0].toUpperCase() : '?',
                    style: TextStyle(
                      fontSize: isMobile ? 32 : 40,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF421D5E),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            _name,
                            style: TextStyle(fontSize: isMobile ? 18 : 20, fontWeight: FontWeight.w800, color: const Color(0xFF1E293B)),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (_id.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Text(
                            '(#${_id.length > 6 ? _id.substring(0, 6) : _id})',
                            style: TextStyle(fontSize: 12, color: Colors.grey[500], fontWeight: FontWeight.w500),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _phone,
                      style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                    ),
                    if (_altPhone.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        _altPhone,
                        style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                      ),
                    ],
                    const SizedBox(height: 8),
                    // Active status badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _isActive ? const Color(0xFFECFDF5) : const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6, height: 6,
                            decoration: BoxDecoration(
                              color: _isActive ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _isActive ? 'Active' : 'Inactive',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: _isActive ? const Color(0xFF059669) : const Color(0xFFDC2626),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (isMobile)
            Column(
              children: [
                _profileStatMobile(Icons.calendar_today_outlined, 'Since $_joinedYear'),
                _profileStatMobile(Icons.location_on_outlined, _location),
                _profileStatMobile(Icons.anchor_outlined, _radius),
                _profileStatMobile(Icons.payments_outlined, _rate),
              ],
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _profileStat('Working Since', _joinedYear),
                _profileStat('Location', _location),
                _profileStat('Wage', _rate),
                _profileStat('Service Radius', _radius),
              ],
            ),
        ],
      ),
    );
  }

  Widget _profileStatMobile(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF475569), fontFamily: 'Manrope'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8), fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
          value.isNotEmpty ? value : 'N/A',
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF1E293B)),
        ),
      ],
    );
  }

  Widget _buildServicesCard({bool isMobile = false}) {
    if (_skills.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFFFDF4FF),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Services Offered',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF1E293B)),
            ),
            const SizedBox(height: 16),
            Text(
              'No services listed yet.',
              style: TextStyle(fontSize: 13, color: Colors.grey[400]),
            ),
          ],
        ),
      );
    }

    final skillIcons = {
      'carpentry': Icons.carpenter_outlined,
      'construction': Icons.construction_outlined,
      'plumbing': Icons.plumbing_outlined,
      'electrical': Icons.electrical_services_outlined,
      'painting': Icons.format_paint_outlined,
      'concrete work': Icons.view_in_ar_outlined,
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFFDF4FF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Services Offered',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF1E293B)),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: isMobile ? 12 : 32,
            runSpacing: 16,
            children: _skills.map((skill) {
              final icon = skillIcons[skill.toLowerCase()] ?? Icons.build_outlined;
              return _serviceItem(icon, skill);
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _serviceItem(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: const Color(0xFFEA580C)),
        const SizedBox(width: 10),
        Text(
          label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1E293B), fontFamily: 'Manrope'),
        ),
      ],
    );
  }

  Widget _buildQuickStats({bool isRow = false}) {
    final List<Map<String, String>> stats = [
      {'label': 'Projects', 'value': '—'},
      {'label': 'Ongoing', 'value': '—'},
      {'label': 'Completed', 'value': '—'},
    ];

    if (isRow) {
      return Row(
        children: stats.map((s) => Expanded(child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: _statIndicator(s['value']!, s['label']!),
        ))).toList(),
      );
    }

    return Column(
      children: stats.map((s) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: _statIndicator(s['value']!, s['label']!),
      )).toList(),
    );
  }

  Widget _statIndicator(String value, String label) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF1E293B)),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  // ─── Coming Soon Sections ───────────────────────────────────────────────

  Widget _buildComingSoonSection(String title, IconData icon, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1E293B),
                  fontFamily: 'Manrope',
                ),
              ),
              const Spacer(),
              _ComingSoonBadge(),
            ],
          ),
          const SizedBox(height: 32),
          // Placeholder cards with shimmer-like animation
          ...List.generate(2, (i) => _ComingSoonProjectTile(delay: i * 150)),
          const SizedBox(height: 24),
          Center(
            child: Column(
              children: [
                _PulsingIcon(icon: icon),
                const SizedBox(height: 16),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8), fontFamily: 'Manrope'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComingSoonCard(String title, IconData icon, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF1E293B)),
              ),
              const Spacer(),
              _ComingSoonBadge(),
            ],
          ),
          const SizedBox(height: 24),
          Center(
            child: Column(
              children: [
                _PulsingIcon(icon: icon, size: 40),
                const SizedBox(height: 12),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Animation Widgets ───────────────────────────────────────────────────────

/// Slide-in from bottom animation wrapper
class _AnimatedSlideIn extends StatelessWidget {
  final int delay;
  final Widget child;

  const _AnimatedSlideIn({required this.delay, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 500 + delay),
      curve: Curves.easeOutCubic,
      builder: (_, value, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: child,
    );
  }
}

/// Animated action chip for edit button
class _AnimatedActionChip extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _AnimatedActionChip({required this.icon, required this.label, required this.onTap});

  @override
  State<_AnimatedActionChip> createState() => _AnimatedActionChipState();
}

class _AnimatedActionChipState extends State<_AnimatedActionChip> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: _isHovered ? const Color(0xFF421D5E) : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: _isHovered ? const Color(0xFF421D5E) : const Color(0xFFE2E8F0)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, size: 16, color: _isHovered ? Colors.white : const Color(0xFF64748B)),
              const SizedBox(width: 6),
              Text(widget.label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _isHovered ? Colors.white : const Color(0xFF64748B))),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Coming Soon" pill badge with gradient
class _ComingSoonBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutBack,
      builder: (_, v, child) => Transform.scale(scale: v, child: child),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF7C3AED), Color(0xFF421D5E)],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF7C3AED).withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.rocket_launch_rounded, size: 12, color: Colors.white),
            SizedBox(width: 4),
            Text(
              'Coming Soon',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 0.5),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pulsing icon widget for coming-soon sections
class _PulsingIcon extends StatefulWidget {
  final IconData icon;
  final double size;

  const _PulsingIcon({required this.icon, this.size = 48});

  @override
  State<_PulsingIcon> createState() => _PulsingIconState();
}

class _PulsingIconState extends State<_PulsingIcon> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        final v = _ctrl.value;
        return Container(
          padding: EdgeInsets.all(widget.size * 0.4),
          decoration: BoxDecoration(
            color: Color.lerp(const Color(0xFFF3E8FF), const Color(0xFFE9D5FF), v),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF7C3AED).withOpacity(0.08 + 0.06 * v),
                blurRadius: 16 + 8 * v,
                spreadRadius: 2 * v,
              ),
            ],
          ),
          child: Icon(widget.icon, size: widget.size, color: const Color(0xFF421D5E)),
        );
      },
    );
  }
}

/// Skeletal project tile placeholder for coming-soon
class _ComingSoonProjectTile extends StatefulWidget {
  final int delay;
  const _ComingSoonProjectTile({this.delay = 0});

  @override
  State<_ComingSoonProjectTile> createState() => _ComingSoonProjectTileState();
}

class _ComingSoonProjectTileState extends State<_ComingSoonProjectTile> with SingleTickerProviderStateMixin {
  late AnimationController _shimmer;

  @override
  void initState() {
    super.initState();
    _shimmer = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))
      ..repeat();
  }

  @override
  void dispose() {
    _shimmer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AnimatedBuilder(
        animation: _shimmer,
        builder: (_, __) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFAFBFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFF1F5F9)),
            ),
            child: Row(
              children: [
                _shimmerBlock(48, 48, borderRadius: 10),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _shimmerBlock(double.infinity, 12),
                      const SizedBox(height: 8),
                      _shimmerBlock(120, 10),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                _shimmerBlock(60, 24, borderRadius: 12),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _shimmerBlock(double width, double height, {double borderRadius = 4}) {
    final v = _shimmer.value;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: LinearGradient(
          begin: Alignment(-1.0 + 2.0 * v, 0),
          end: Alignment(1.0 + 2.0 * v, 0),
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
