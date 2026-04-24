import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/labor_provider.dart';
import '../../../features/home/screens/labors_screen.dart';
import '../widgets/home_header.dart';
import '../widgets/labour_contractor_drawer.dart';
import '../../../core/widgets/responsive_layout.dart';
import 'dart:math' as math;

class LabourContractorHomeScreen extends StatefulWidget {
  const LabourContractorHomeScreen({super.key});

  @override
  State<LabourContractorHomeScreen> createState() => _LabourContractorHomeScreenState();
}

class _LabourContractorHomeScreenState extends State<LabourContractorHomeScreen>
    with TickerProviderStateMixin {
  String _activeFilter = 'M';
  late AnimationController _staggerCtrl;

  @override
  void initState() {
    super.initState();
    _staggerCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
      ..forward();
  }

  @override
  void dispose() {
    _staggerCtrl.dispose();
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
    return Scaffold(
      backgroundColor: Colors.white,
      drawer: const LabourContractorDrawer(
        activeItem: 'Home',
        homeRoute: '/labour-contractor-home',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeHeader(
                userName: 'Alexa',
                location: 'Kochi, Kerala',
                trailingWidget: _buildWMTFilter(),
              ),
              const SizedBox(height: 20),
              _StaggeredFadeIn(animation: _staggerCtrl, delay: 0.0, child: _buildStatsGrid()),
              const SizedBox(height: 24),
              _StaggeredFadeIn(animation: _staggerCtrl, delay: 0.1, child: _buildProjectNearDeadline()),
              const SizedBox(height: 24),
              _StaggeredFadeIn(animation: _staggerCtrl, delay: 0.2, child: _buildAnalyticsHistory()),
              const SizedBox(height: 24),
              _StaggeredFadeIn(animation: _staggerCtrl, delay: 0.3, child: _buildTeamSection()),
              const SizedBox(height: 24),
              _StaggeredFadeIn(animation: _staggerCtrl, delay: 0.4, child: _buildEarningsOverview()),
              const SizedBox(height: 24),
              _StaggeredFadeIn(animation: _staggerCtrl, delay: 0.5, child: _buildProjectHistory()),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDesktop(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isExtraWide = constraints.maxWidth > 1200;
        final bool isMediumDesktop = constraints.maxWidth > 1000;

        return Scaffold(
          backgroundColor: const Color(0xFFFAFAFA),
          body: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const LabourContractorDrawer(
                activeItem: 'Home',
                homeRoute: '/labour-contractor-home',
                isSidebar: true,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: isExtraWide ? 40 : 20, 
                    vertical: 20
                  ),
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HomeHeader(
                        userName: 'Alexa',
                        location: 'Kochi, Kerala',
                        isDesktop: true,
                        trailingWidget: _buildWMTFilter(),
                      ),
                      const SizedBox(height: 32),
                      if (isMediumDesktop)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Left Main Content Column
                            Expanded(
                              flex: isExtraWide ? 5 : 4,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _StaggeredFadeIn(animation: _staggerCtrl, delay: 0.0, child: _buildStatsGrid(isDesktop: true, isExtraWide: isExtraWide)),
                                  const SizedBox(height: 24),
                                  _StaggeredFadeIn(animation: _staggerCtrl, delay: 0.1, child: _buildProjectNearDeadline(isDesktop: true)),
                                  const SizedBox(height: 24),
                                  _StaggeredFadeIn(animation: _staggerCtrl, delay: 0.2, child: _buildAnalyticsHistory(isDesktop: true)),
                                  const SizedBox(height: 24),
                                  _StaggeredFadeIn(animation: _staggerCtrl, delay: 0.3, child: _buildTeamSection(isDesktop: true)),
                                ],
                              ),
                            ),
                            const SizedBox(width: 32),
                            // Right Side Panel
                            Expanded(
                              flex: isExtraWide ? 2 : 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _StaggeredFadeIn(animation: _staggerCtrl, delay: 0.15, child: _buildEarningsOverview(isDesktop: true, isStacked: false)),
                                  const SizedBox(height: 24),
                                  _StaggeredFadeIn(animation: _staggerCtrl, delay: 0.25, child: _buildProjectHistory(isDesktop: true)),
                                  const SizedBox(height: 24),
                                  _StaggeredFadeIn(animation: _staggerCtrl, delay: 0.35, child: _buildQuickActions(isDesktop: true)),
                                ],
                              ),
                            ),
                          ],
                        )
                      else // Stacked layout for smaller desktop/tablet
                        Column(
                          children: [
                            _StaggeredFadeIn(animation: _staggerCtrl, delay: 0.0, child: _buildStatsGrid(isDesktop: true, isExtraWide: false)),
                            const SizedBox(height: 24),
                            _StaggeredFadeIn(animation: _staggerCtrl, delay: 0.1, child: _buildProjectNearDeadline(isDesktop: true)),
                            const SizedBox(height: 24),
                            _StaggeredFadeIn(animation: _staggerCtrl, delay: 0.2, child: _buildEarningsOverview(isDesktop: true, isStacked: true)),
                            const SizedBox(height: 24),
                            _StaggeredFadeIn(animation: _staggerCtrl, delay: 0.3, child: _buildAnalyticsHistory(isDesktop: true)),
                            const SizedBox(height: 24),
                            _StaggeredFadeIn(animation: _staggerCtrl, delay: 0.4, child: _buildTeamSection(isDesktop: true)),
                            const SizedBox(height: 24),
                            _StaggeredFadeIn(animation: _staggerCtrl, delay: 0.5, child: _buildProjectHistory(isDesktop: true)),
                          ],
                        ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }
    );
  }

  // ═══════════════════════════════ WMT FILTER ═══════════════════════════════

  Widget _buildWMTFilter() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: ['W', 'M', 'Y'].map((filter) {
          final isActive = _activeFilter == filter;
          return GestureDetector(
            onTap: () => setState(() => _activeFilter = filter),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isActive ? Colors.black : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
              ),
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 250),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isActive ? Colors.white : Colors.grey[600]!,
                ),
                child: Text(filter),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ═══════════════════════════════ STATS GRID ═══════════════════════════════

  Widget _buildStatsGrid({bool isDesktop = false, bool isExtraWide = true}) {
    final stats = [
      {'title': 'Total Labours', 'count': '124', 'trend': '+2% Past month', 'color': const Color(0xFF7B61FF)},
      {'title': 'Active Labours', 'count': '98', 'trend': '+3% Past month', 'color': const Color(0xFF4CAF50)},
      {'title': 'On Leave', 'count': '11', 'trend': '-1% Past month', 'color': const Color(0xFFEF5350)},
      {'title': 'Pending Requests', 'count': '24', 'trend': '+5% Past month', 'color': const Color(0xFF00B0FF)},
    ];

    return Padding(
      padding: isDesktop ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: isDesktop ? (isExtraWide ? 4 : 2) : 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          mainAxisExtent: 135,
        ),
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 4,
        itemBuilder: (context, index) {
          final s = stats[index];
          return _AnimatedStatCard(
            title: s['title'] as String,
            count: s['count'] as String,
            trend: s['trend'] as String,
            chartColor: s['color'] as Color,
            delay: index * 150,
          );
        },
      ),
    );
  }

  // ═══════════════════════════════ PROJECT NEAR DEADLINE ════════════════════

  Widget _buildProjectNearDeadline({bool isDesktop = false}) {
    final projects = [
      {'name': 'Skyline Tower', 'location': 'Trivandrum, Kerala', 'deadline': 'Apr 20', 'progress': 0.75, 'labors': '18'},
      {'name': 'Harbour View Complex', 'location': 'Kochi, Kerala', 'deadline': 'Apr 28', 'progress': 0.60, 'labors': '24'},
      {'name': 'Green Valley Villas', 'location': 'Calicut, Kerala', 'deadline': 'May 05', 'progress': 0.42, 'labors': '12'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: isDesktop ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Project Near Deadline',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, fontFamily: 'Manrope'),
              ),
              Row(
                children: [
                  _circleNavButton(Icons.chevron_left),
                  const SizedBox(width: 8),
                  _circleNavButton(Icons.chevron_right),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: isDesktop ? 170 : 160,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: isDesktop ? 0 : 24),
            itemCount: projects.length,
            itemBuilder: (context, index) {
              final p = projects[index];
              return _DeadlineProjectCard(
                name: p['name'] as String,
                location: p['location'] as String,
                deadline: p['deadline'] as String,
                progress: p['progress'] as double,
                laborCount: p['labors'] as String,
                delay: index * 100,
                isDesktop: isDesktop,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _circleNavButton(IconData icon) {
    return _HoverScale(
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F8F8),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFE0E0E0)),
        ),
        child: Icon(icon, size: 20, color: Colors.grey[700]),
      ),
    );
  }

  // ═══════════════════════════════ ANALYTICS ════════════════════════════════

  Widget _buildAnalyticsHistory({bool isDesktop = false}) {
    return Container(
      margin: isDesktop ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.fromLTRB(0, 20, 0, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Analytics History', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, fontFamily: 'Manrope')),
                Row(
                  children: [
                    _legendDot(const Color(0xFF9B8CE0), 'Revenue'),
                    const SizedBox(width: 16),
                    _legendDot(const Color(0xFFCBD5E1), 'Expenses'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 280,
            child: Row(
              children: [
                const Padding(
                  padding: EdgeInsets.only(left: 12, bottom: 30),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('60k', style: TextStyle(fontSize: 11, color: Colors.grey)),
                      Text('50k', style: TextStyle(fontSize: 11, color: Colors.grey)),
                      Text('40k', style: TextStyle(fontSize: 11, color: Colors.grey)),
                      Text('30k', style: TextStyle(fontSize: 11, color: Colors.grey)),
                      Text('20k', style: TextStyle(fontSize: 11, color: Colors.grey)),
                      Text('10k', style: TextStyle(fontSize: 11, color: Colors.grey)),
                      Text('0k', style: TextStyle(fontSize: 11, color: Colors.grey)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    children: [
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return CustomPaint(
                              size: Size(constraints.maxWidth, constraints.maxHeight),
                              painter: _AreaChartPainter(),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Sun', style: TextStyle(fontSize: 11, color: Colors.grey)),
                          Text('Mon', style: TextStyle(fontSize: 11, color: Colors.grey)),
                          Text('Tue', style: TextStyle(fontSize: 11, color: Colors.grey)),
                          Text('Wed', style: TextStyle(fontSize: 11, color: Colors.grey)),
                          Text('Thu', style: TextStyle(fontSize: 11, color: Colors.grey)),
                          Text('Fri', style: TextStyle(fontSize: 11, color: Colors.grey)),
                          Text('Sat', style: TextStyle(fontSize: 11, color: Colors.grey)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[600], fontWeight: FontWeight.w500)),
      ],
    );
  }

  // ═══════════════════════════════ TEAM SECTION ═════════════════════════════

  Widget _buildTeamSection({bool isDesktop = false}) {
    return Consumer<LaborProvider>(
      builder: (context, laborProvider, _) {
        final labors = laborProvider.labors;
        final isLoading = laborProvider.isLoading;

        return Container(
          margin: isDesktop ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: 24),
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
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
                  const Text('Team', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, fontFamily: 'Manrope')),
                  const SizedBox(width: 10),
                  if (labors.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3E8FF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text('${labors.length}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF421D5E))),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Search here...',
                        prefixIcon: const Icon(Icons.search, size: 20),
                        contentPadding: const EdgeInsets.symmetric(vertical: 0),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  _circleNavButton(Icons.tune),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () => context.push('/labors'),
                    child: isDesktop
                        ? _HoverScale(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1B1C1E),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.add, color: Colors.white, size: 20),
                                  SizedBox(width: 8),
                                  Text('Add Labor', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                          )
                        : Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1B1C1E),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.add, color: Colors.white, size: 20),
                          ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF421D5E)),
                  ),
                )
              else if (labors.isEmpty)
                _buildEmptyState(
                  icon: Icons.groups_outlined,
                  title: 'No team members yet',
                  subtitle: 'Tap the + button to add your first labour.',
                  actionLabel: 'Add Labour',
                  onAction: () => context.push('/labors'),
                )
              else if (isDesktop)
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        children: [
                          Expanded(flex: 3, child: Text('NAME', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.grey[500]))),
                          Expanded(flex: 1, child: Text('YEAR', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.grey[500]))),
                          Expanded(flex: 1, child: Text('WAGE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.grey[500]))),
                          Expanded(flex: 1, child: Text('LOCATION', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.grey[500]))),
                          Expanded(flex: 2, child: Text('SERVICES', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.grey[500]))),
                          const SizedBox(width: 30),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    SizedBox(
                      height: math.min(450.0, labors.length * 78.0),
                      child: ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        itemCount: labors.length,
                        itemBuilder: (_, i) => _buildTeamMemberRowFromLabor(labors[i]),
                      ),
                    ),
                  ],
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: labors.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) => _buildTeamMemberCardFromLabor(labors[i]),
                ),
            ],
          ),
        );
      },
    );
  }

  // ═══════════════════════════════ EARNINGS OVERVIEW ════════════════════════

  Widget _buildEarningsOverview({bool isDesktop = false, bool isStacked = false}) {
    return Container(
      margin: (!isDesktop || isStacked) ? const EdgeInsets.symmetric(horizontal: 24) : EdgeInsets.zero,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Earnings Overview', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.trending_up, size: 14, color: Color(0xFF10B981)),
                    SizedBox(width: 4),
                    Text('+12.5%', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF10B981))),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              const _AnimatedCounter(target: 125000, prefix: '₹', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Color(0xFF1E293B))),
              Text(' / 2,40,000', style: TextStyle(fontSize: 14, color: Colors.grey[400])),
            ],
          ),
          const SizedBox(height: 8),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 0.52),
              duration: const Duration(milliseconds: 1200),
              curve: Curves.easeOutCubic,
              builder: (_, v, __) => LinearProgressIndicator(
                value: v,
                minHeight: 6,
                backgroundColor: const Color(0xFFF1F5F9),
                valueColor: const AlwaysStoppedAnimation(Color(0xFF421D5E)),
              ),
            ),
          ),
          const SizedBox(height: 24),
          if (isDesktop)
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      _earningsListItem('Helper', '121', const Color(0xFF7B61FF)),
                      _earningsListItem('Painter', '89', const Color(0xFFEA580C)),
                      _earningsListItem('Carpenter', '64', const Color(0xFF10B981)),
                      _earningsListItem('Electrician', '42', const Color(0xFF00B0FF)),
                    ],
                  ),
                ),
                const SizedBox(width: 40),
                SizedBox(
                  width: 140,
                  height: 140,
                  child: _AnimatedGauge(total: 249),
                ),
              ],
            )
          else
            Column(
              children: [
                Center(
                  child: SizedBox(
                    width: 180,
                    height: 180,
                    child: _AnimatedGauge(total: 249, size: 180),
                  ),
                ),
                const SizedBox(height: 30),
                _earningsListItem('Helper', '121', const Color(0xFF7B61FF)),
                _earningsListItem('Painter', '89', const Color(0xFFEA580C)),
                _earningsListItem('Carpenter', '64', const Color(0xFF10B981)),
                _earningsListItem('Electrician', '42', const Color(0xFF00B0FF)),
              ],
            ),
        ],
      ),
    );
  }

  Widget _earningsListItem(String label, String count, Color dotColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle)),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(fontSize: 14, color: Color(0xFF475569))),
          const Spacer(),
          Text(count, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  // ═══════════════════════════════ PROJECT HISTORY ══════════════════════════

  Widget _buildProjectHistory({bool isDesktop = false}) {
    final history = [
      {'name': 'Marina Heights', 'status': 'Completed', 'date': 'Mar 2026', 'value': '₹4.5L', 'color': const Color(0xFF10B981)},
      {'name': 'Palm Residency', 'status': 'Completed', 'date': 'Feb 2026', 'value': '₹3.2L', 'color': const Color(0xFF10B981)},
      {'name': 'Lakeview Apartments', 'status': 'Delayed', 'date': 'Jan 2026', 'value': '₹6.8L', 'color': const Color(0xFFEF4444)},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: isDesktop ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(child: Text('Project History', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800), overflow: TextOverflow.ellipsis)),
              TextButton(onPressed: () {}, child: const Text('View All', style: TextStyle(color: Color(0xFF7B61FF)))),
            ],
          ),
        ),
        ...history.asMap().entries.map((entry) {
          final i = entry.key;
          final h = entry.value;
          return Padding(
            padding: isDesktop ? const EdgeInsets.only(bottom: 12) : const EdgeInsets.only(left: 24, right: 24, bottom: 12),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: Duration(milliseconds: 400 + i * 150),
              curve: Curves.easeOutCubic,
              builder: (_, v, child) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 12 * (1 - v)), child: child)),
              child: _ProjectHistoryTile(
                name: h['name'] as String,
                status: h['status'] as String,
                date: h['date'] as String,
                value: h['value'] as String,
                statusColor: h['color'] as Color,
              ),
            ),
          );
        }),
      ],
    );
  }

  // ═══════════════════════════════ QUICK ACTIONS ════════════════════════════

  Widget _buildQuickActions({bool isDesktop = false}) {
    final actions = [
      {'icon': Icons.groups_outlined, 'label': 'Manage Labors', 'route': '/labors'},
      {'icon': Icons.shopping_bag_outlined, 'label': 'Kallisto Hub', 'route': '/contractor-hub'},
      {'icon': Icons.notifications_outlined, 'label': 'Notifications', 'route': '/notifications'},
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Quick Actions', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          ...actions.map((a) => _QuickActionTile(
            icon: a['icon'] as IconData,
            label: a['label'] as String,
            onTap: () => context.push(a['route'] as String),
          )),
        ],
      ),
    );
  }

  // ═══════════════════════════════ HELPERS ══════════════════════════════════

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color(0xFFF8F4FF),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 40, color: const Color(0xFF421D5E)),
            ),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1E293B))),
            const SizedBox(height: 8),
            Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8))),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.add, size: 16),
                label: Text(actionLabel),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B1C1E),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTeamMemberRowFromLabor(Labor labor) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => context.push('/labor-detail', extra: labor.toMap()),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9))),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                flex: 3,
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: const Color(0xFFF1F5F9),
                      child: Text(
                        labor.name.isNotEmpty ? labor.name[0].toUpperCase() : '?',
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF421D5E)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(labor.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                          Text(labor.phone, style: const TextStyle(color: Colors.grey, fontSize: 10)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(flex: 1, child: Text(labor.joinedYear, style: const TextStyle(color: Colors.black87, fontSize: 11, fontWeight: FontWeight.w600))),
              Expanded(flex: 1, child: Text(labor.rate, style: const TextStyle(color: Colors.black87, fontSize: 11, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
              Expanded(flex: 1, child: Text(labor.location, style: const TextStyle(color: Colors.black87, fontSize: 11, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis, maxLines: 2)),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (labor.skills.isNotEmpty) Text(labor.skills[0], style: const TextStyle(color: Colors.black87, fontSize: 10, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis),
                    if (labor.skills.length > 1) Text(labor.skills[1], style: const TextStyle(color: Colors.black87, fontSize: 10, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis),
                    if (labor.skills.length > 2) Text('+${labor.skills.length - 2} more', style: TextStyle(color: Colors.grey[500], fontSize: 10)),
                  ],
                ),
              ),
              const SizedBox(width: 30, child: Icon(Icons.chevron_right, color: Colors.grey, size: 18)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTeamMemberCardFromLabor(Labor labor) {
    return GestureDetector(
      onTap: () => context.push('/labor-detail', extra: labor.toMap()),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFF1F5F9)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: const Color(0xFFF1F5F9),
                  child: Text(
                    labor.name.isNotEmpty ? labor.name[0].toUpperCase() : '?',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18, color: Color(0xFF421D5E)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(labor.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                      const SizedBox(height: 2),
                      Text(labor.phone, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: labor.isActive ? const Color(0xFFECFDF5) : const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    labor.isActive ? 'Active' : 'Inactive',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: labor.isActive ? const Color(0xFF10B981) : const Color(0xFFEF4444)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _memberInfoRow(Icons.location_on_outlined, labor.location),
            _memberInfoRow(Icons.near_me_outlined, labor.radius),
            if (labor.skills.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ...labor.skills.take(2).map((s) => _skillChip(s)),
                  if (labor.skills.length > 2) _skillChip('+${labor.skills.length - 2} more', isGhost: true),
                ],
              ),
            ],
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.payments_outlined, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(labor.rate, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  ],
                ),
                Row(
                  children: [
                    Icon(Icons.calendar_today_outlined, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text('Since ${labor.joinedYear}', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _memberInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: TextStyle(color: Colors.grey[800], fontSize: 13))),
        ],
      ),
    );
  }

  Widget _skillChip(String label, {bool isGhost = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isGhost ? Colors.transparent : const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(6),
        border: isGhost ? null : Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 12, color: isGhost ? Colors.grey : Colors.black, fontWeight: FontWeight.w500),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//                           ANIMATION WIDGETS
// ═══════════════════════════════════════════════════════════════════════════════

/// Staggered fade-in + slide-up wrapper
class _StaggeredFadeIn extends StatelessWidget {
  final Animation<double> animation;
  final double delay;
  final Widget child;

  const _StaggeredFadeIn({required this.animation, required this.delay, required this.child});

  @override
  Widget build(BuildContext context) {
    final begin = delay;
    final end = (delay + 0.4).clamp(0.0, 1.0);
    final curved = CurvedAnimation(
      parent: animation,
      curve: Interval(begin, end, curve: Curves.easeOutCubic),
    );
    return AnimatedBuilder(
      animation: curved,
      builder: (_, child) => Opacity(
        opacity: curved.value,
        child: Transform.translate(
          offset: Offset(0, 24 * (1 - curved.value)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// Hover scale effect for interactive elements
class _HoverScale extends StatefulWidget {
  final Widget child;
  const _HoverScale({required this.child});

  @override
  State<_HoverScale> createState() => _HoverScaleState();
}

class _HoverScaleState extends State<_HoverScale> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedScale(
        scale: _hovered ? 1.05 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: widget.child,
      ),
    );
  }
}

/// Animated stat card with counting animation
class _AnimatedStatCard extends StatelessWidget {
  final String title;
  final String count;
  final String trend;
  final Color chartColor;
  final int delay;

  const _AnimatedStatCard({
    required this.title,
    required this.count,
    required this.trend,
    required this.chartColor,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 600 + delay),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => Opacity(
        opacity: v,
        child: Transform.scale(scale: 0.9 + 0.1 * v, child: child),
      ),
      child: _HoverScale(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFF1F5F9)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: TextStyle(fontSize: 12, color: Colors.grey[500], fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _AnimatedCounter(
                    target: int.tryParse(count) ?? 0,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF1E293B)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SizedBox(
                      height: 40,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(
                            top: -12,
                            right: 0,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(trend.contains('+') ? Icons.arrow_upward : Icons.arrow_downward, size: 10, color: chartColor),
                                const SizedBox(width: 1),
                                Text(
                                  trend.split(' ')[0],
                                  style: TextStyle(fontSize: 10, color: chartColor, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                          Positioned.fill(
                            child: CustomPaint(painter: _MiniChartPainter(color: chartColor)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: chartColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(trend, style: TextStyle(fontSize: 10, color: chartColor, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Animated counter that counts from 0 to target
class _AnimatedCounter extends StatelessWidget {
  final int target;
  final String prefix;
  final TextStyle style;

  const _AnimatedCounter({required this.target, this.prefix = '', required this.style});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: 0, end: target),
      duration: const Duration(milliseconds: 1000),
      curve: Curves.easeOutCubic,
      builder: (_, v, __) {
        String display;
        if (target >= 1000) {
          display = '$prefix${_formatNumber(v)}';
        } else {
          display = '$prefix$v';
        }
        return Text(display, style: style);
      },
    );
  }

  String _formatNumber(int n) {
    if (n >= 100000) {
      return '${(n / 100000).toStringAsFixed(0)},${((n % 100000) / 1000).toStringAsFixed(0).padLeft(2, '0')},000';
    }
    final s = n.toString();
    final result = StringBuffer();
    int count = 0;
    for (int i = s.length - 1; i >= 0; i--) {
      result.write(s[i]);
      count++;
      if (count == 3 && i > 0) { result.write(','); count = 0; }
      else if (count > 3 && (count - 3) % 2 == 0 && i > 0) { result.write(','); }
    }
    return result.toString().split('').reversed.join();
  }
}

/// Deadline project card with animated progress
class _DeadlineProjectCard extends StatelessWidget {
  final String name;
  final String location;
  final String deadline;
  final double progress;
  final String laborCount;
  final int delay;
  final bool isDesktop;

  const _DeadlineProjectCard({
    required this.name,
    required this.location,
    required this.deadline,
    required this.progress,
    required this.laborCount,
    required this.delay,
    required this.isDesktop,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 500 + delay),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => Opacity(opacity: v, child: Transform.translate(offset: Offset(20 * (1 - v), 0), child: child)),
      child: Container(
        width: isDesktop ? 340 : 280,
        margin: const EdgeInsets.only(right: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF1F5F9)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF7B61FF), Color(0xFF421D5E)]),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.domain, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14), overflow: TextOverflow.ellipsis),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, size: 12, color: Color(0xFF94A3B8)),
                          const SizedBox(width: 4),
                          Expanded(child: Text(location, style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)), overflow: TextOverflow.ellipsis)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Animated progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: progress),
                duration: Duration(milliseconds: 800 + delay),
                curve: Curves.easeOutCubic,
                builder: (_, v, __) => LinearProgressIndicator(
                  value: v,
                  minHeight: 6,
                  backgroundColor: const Color(0xFFF1F5F9),
                  valueColor: AlwaysStoppedAnimation(progress > 0.7 ? const Color(0xFFEF4444) : const Color(0xFF421D5E)),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.access_time, size: 14, color: progress > 0.7 ? const Color(0xFFEF4444) : const Color(0xFF94A3B8)),
                    const SizedBox(width: 4),
                    Text(deadline, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: progress > 0.7 ? const Color(0xFFEF4444) : const Color(0xFF475569))),
                  ],
                ),
                Row(
                  children: [
                    const Icon(Icons.people_outline, size: 14, color: Color(0xFF94A3B8)),
                    const SizedBox(width: 4),
                    Text('$laborCount labors', style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
                  ],
                ),
                Text('${(progress * 100).toInt()}%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF421D5E))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Project history tile
class _ProjectHistoryTile extends StatefulWidget {
  final String name;
  final String status;
  final String date;
  final String value;
  final Color statusColor;

  const _ProjectHistoryTile({
    required this.name,
    required this.status,
    required this.date,
    required this.value,
    required this.statusColor,
  });

  @override
  State<_ProjectHistoryTile> createState() => _ProjectHistoryTileState();
}

class _ProjectHistoryTileState extends State<_ProjectHistoryTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _hovered ? const Color(0xFFFAF5FF) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _hovered ? const Color(0xFFE9D5FF) : const Color(0xFFF1F5F9)),
        ),
        child: Row(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: widget.statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                widget.status == 'Completed' ? Icons.check_circle_outline : Icons.warning_amber_rounded,
                color: widget.statusColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  const SizedBox(height: 2),
                  Text(widget.date, style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(widget.value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                const SizedBox(height: 2),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: widget.statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(widget.status, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: widget.statusColor)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Quick action tile
class _QuickActionTile extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionTile({required this.icon, required this.label, required this.onTap});

  @override
  State<_QuickActionTile> createState() => _QuickActionTileState();
}

class _QuickActionTileState extends State<_QuickActionTile> {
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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: _hovered ? const Color(0xFFF8F4FF) : const Color(0xFFFAFBFC),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _hovered ? const Color(0xFFE9D5FF) : const Color(0xFFF1F5F9)),
          ),
          child: Row(
            children: [
              Icon(widget.icon, size: 20, color: const Color(0xFF421D5E)),
              const SizedBox(width: 12),
              Text(widget.label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF1E293B))),
              const Spacer(),
              AnimatedRotation(
                turns: _hovered ? 0.0 : 0,
                duration: const Duration(milliseconds: 200),
                child: Icon(Icons.chevron_right, size: 18, color: _hovered ? const Color(0xFF421D5E) : const Color(0xFFCBD5E1)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Animated circular gauge widget
class _AnimatedGauge extends StatelessWidget {
  final int total;
  final double size;

  const _AnimatedGauge({required this.total, this.size = 140});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1200),
      curve: Curves.easeOutCubic,
      builder: (_, v, __) {
        return Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: Size(size, size),
              painter: _CircularGaugePainter(progress: v),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _AnimatedCounter(
                  target: total,
                  style: TextStyle(fontSize: size > 160 ? 28 : 24, fontWeight: FontWeight.w900, color: const Color(0xFF1E293B)),
                ),
                Text('Total Works', style: TextStyle(fontSize: size > 160 ? 12 : 10, color: Colors.grey)),
              ],
            ),
          ],
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//                           CUSTOM PAINTERS
// ═══════════════════════════════════════════════════════════════════════════════

class _MiniChartPainter extends CustomPainter {
  final Color color;
  _MiniChartPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final path = Path();
    path.moveTo(0, size.height * 0.8);
    path.quadraticBezierTo(size.width * 0.25, size.height * 0.9, size.width * 0.5, size.height * 0.3);
    path.quadraticBezierTo(size.width * 0.75, size.height * 0.1, size.width, size.height * 0.5);

    final fillPath = Path.from(path);
    fillPath.lineTo(size.width, size.height);
    fillPath.lineTo(0, size.height);
    fillPath.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color.withOpacity(0.3), color.withOpacity(0.0)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _AreaChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final dashPaint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..strokeWidth = 1;

    const rows = 6;
    final rowH = size.height / rows;
    for (var i = 0; i <= rows; i++) {
      final y = i * rowH;
      _drawDashedLine(canvas, Offset(0, y), Offset(size.width, y), dashPaint);
    }

    final primaryPoints = [
      Offset(0, size.height * 0.85),
      Offset(size.width * 0.05, size.height * 0.82),
      Offset(size.width * 0.10, size.height * 0.70),
      Offset(size.width * 0.15, size.height * 0.65),
      Offset(size.width * 0.20, size.height * 0.55),
      Offset(size.width * 0.25, size.height * 0.42),
      Offset(size.width * 0.28, size.height * 0.35),
      Offset(size.width * 0.30, size.height * 0.48),
      Offset(size.width * 0.35, size.height * 0.38),
      Offset(size.width * 0.40, size.height * 0.40),
      Offset(size.width * 0.45, size.height * 0.42),
      Offset(size.width * 0.50, size.height * 0.38),
      Offset(size.width * 0.55, size.height * 0.45),
      Offset(size.width * 0.60, size.height * 0.35),
      Offset(size.width * 0.65, size.height * 0.50),
      Offset(size.width * 0.70, size.height * 0.60),
      Offset(size.width * 0.75, size.height * 0.55),
      Offset(size.width * 0.80, size.height * 0.65),
      Offset(size.width * 0.85, size.height * 0.58),
      Offset(size.width * 0.90, size.height * 0.60),
      Offset(size.width * 0.95, size.height * 0.55),
      Offset(size.width, size.height * 0.58),
    ];

    final primaryPath = Path();
    primaryPath.moveTo(primaryPoints[0].dx, primaryPoints[0].dy);
    for (var i = 1; i < primaryPoints.length; i++) {
      final prev = primaryPoints[i - 1];
      final curr = primaryPoints[i];
      final cpX = (prev.dx + curr.dx) / 2;
      primaryPath.cubicTo(cpX, prev.dy, cpX, curr.dy, curr.dx, curr.dy);
    }

    final fillPath = Path.from(primaryPath);
    fillPath.lineTo(size.width, size.height);
    fillPath.lineTo(0, size.height);
    fillPath.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFFD6C7FF).withOpacity(0.5),
          const Color(0xFFD6C7FF).withOpacity(0.05),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(fillPath, fillPaint);

    final primaryLinePaint = Paint()
      ..color = const Color(0xFF9B8CE0)
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke;
    canvas.drawPath(primaryPath, primaryLinePaint);

    final secondaryPoints = [
      Offset(0, size.height * 0.92),
      Offset(size.width * 0.08, size.height * 0.88),
      Offset(size.width * 0.15, size.height * 0.80),
      Offset(size.width * 0.22, size.height * 0.75),
      Offset(size.width * 0.30, size.height * 0.68),
      Offset(size.width * 0.38, size.height * 0.72),
      Offset(size.width * 0.45, size.height * 0.65),
      Offset(size.width * 0.52, size.height * 0.70),
      Offset(size.width * 0.60, size.height * 0.72),
      Offset(size.width * 0.68, size.height * 0.78),
      Offset(size.width * 0.75, size.height * 0.70),
      Offset(size.width * 0.82, size.height * 0.65),
      Offset(size.width * 0.90, size.height * 0.72),
      Offset(size.width, size.height * 0.80),
    ];

    final secondaryPath = Path();
    secondaryPath.moveTo(secondaryPoints[0].dx, secondaryPoints[0].dy);
    for (var i = 1; i < secondaryPoints.length; i++) {
      final prev = secondaryPoints[i - 1];
      final curr = secondaryPoints[i];
      final cpX = (prev.dx + curr.dx) / 2;
      secondaryPath.cubicTo(cpX, prev.dy, cpX, curr.dy, curr.dx, curr.dy);
    }

    final secondaryLinePaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawPath(secondaryPath, secondaryLinePaint);

    final indicatorX = size.width * 0.60;
    final indicatorTopY = size.height * 0.25;

    final indicatorPaint = Paint()
      ..color = const Color(0xFF334155)
      ..strokeWidth = 2;
    canvas.drawLine(Offset(indicatorX, indicatorTopY), Offset(indicatorX, size.height), indicatorPaint);

    canvas.drawCircle(Offset(indicatorX, indicatorTopY), 8, Paint()..color = const Color(0xFF334155));
    canvas.drawCircle(Offset(indicatorX, indicatorTopY), 4, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(indicatorX, indicatorTopY), 2, Paint()..color = const Color(0xFF334155));
  }

  void _drawDashedLine(Canvas canvas, Offset start, Offset end, Paint paint) {
    const dashWidth = 6.0;
    const dashSpace = 4.0;
    final dx = end.dx - start.dx;
    var drawn = 0.0;
    while (drawn < dx) {
      final segEnd = (drawn + dashWidth).clamp(0.0, dx);
      canvas.drawLine(Offset(start.dx + drawn, start.dy), Offset(start.dx + segEnd, start.dy), paint);
      drawn += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CircularGaugePainter extends CustomPainter {
  final double progress;
  _CircularGaugePainter({this.progress = 1.0});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2;

    const totalTicks = 60;
    final activeTicks = (45 * progress).round();

    for (var i = 0; i < totalTicks; i++) {
      final angle = (i * 2 * math.pi / totalTicks) - (math.pi / 2);
      final start = Offset(
        center.dx + (radius - 12) * math.cos(angle),
        center.dy + (radius - 12) * math.sin(angle),
      );
      final end = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );

      paint.color = i < activeTicks ? Colors.black : Colors.grey[200]!;
      canvas.drawLine(start, end, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CircularGaugePainter oldDelegate) => oldDelegate.progress != progress;
}
