import 'package:flutter/material.dart';
import '../widgets/home_header.dart';
import '../widgets/labour_contractor_drawer.dart';
import '../../../core/widgets/responsive_layout.dart';
import 'dart:math' as math;

class LabourContractorHomeScreen extends StatefulWidget {
  const LabourContractorHomeScreen({super.key});

  @override
  State<LabourContractorHomeScreen> createState() => _LabourContractorHomeScreenState();
}

class _LabourContractorHomeScreenState extends State<LabourContractorHomeScreen> {
  String _activeFilter = 'M';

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
              _buildStatsGrid(),
              const SizedBox(height: 24),
              _buildProjectNearDeadline(),
              const SizedBox(height: 24),
              _buildAnalyticsHistory(),
              const SizedBox(height: 24),
              _buildTeamSection(),
              const SizedBox(height: 24),
              _buildEarningsOverview(),
              const SizedBox(height: 24),
              _buildProjectHistory(),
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
                                  _buildStatsGrid(isDesktop: true, isExtraWide: isExtraWide),
                                  const SizedBox(height: 24),
                                  _buildProjectNearDeadline(isDesktop: true),
                                  const SizedBox(height: 24),
                                  _buildAnalyticsHistory(isDesktop: true),
                                  const SizedBox(height: 24),
                                  _buildTeamSection(isDesktop: true),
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
                                  _buildEarningsOverview(isDesktop: true, isStacked: false),
                                  const SizedBox(height: 24),
                                  _buildProjectHistory(isDesktop: true),
                                ],
                              ),
                            ),
                          ],
                        )
                      else // Stacked layout for smaller desktop/tablet
                        Column(
                          children: [
                            _buildStatsGrid(isDesktop: true, isExtraWide: false),
                            const SizedBox(height: 24),
                            _buildProjectNearDeadline(isDesktop: true),
                            const SizedBox(height: 24),
                            _buildEarningsOverview(isDesktop: true, isStacked: true), 
                            const SizedBox(height: 24),
                            _buildAnalyticsHistory(isDesktop: true),
                            const SizedBox(height: 24),
                            _buildTeamSection(isDesktop: true),
                            const SizedBox(height: 24),
                            _buildProjectHistory(isDesktop: true),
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
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isActive ? Colors.black : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                filter,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isActive ? Colors.white : Colors.grey[600],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildStatsGrid({bool isDesktop = false, bool isExtraWide = true}) {
    return Padding(
      padding: isDesktop ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: isDesktop ? (isExtraWide ? 4 : 2) : 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          mainAxisExtent: 135, // Fixed height permanently fixes bottom overflow
        ),
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 4,
        itemBuilder: (context, index) {
          switch (index) {
            case 0:
              return const _StatCard(title: 'Total Labours', count: '124', trend: '+2% Past month', chartColor: Color(0xFF7B61FF));
            case 1:
              return const _StatCard(title: 'Active Labours', count: '98', trend: '+3% Past month', chartColor: Color(0xFF4CAF50));
            case 2:
              return const _StatCard(title: 'On Leave', count: '11', trend: '+2% Past month', chartColor: Color(0xFFEF5350));
            default:
              return const _StatCard(title: 'Leave Requests Pending', count: '24', trend: '+2% Past month', chartColor: Color(0xFF00B0FF));
          }
        },
      ),
    );
  }

  Widget _buildProjectNearDeadline({bool isDesktop = false}) {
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
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Manrope',
                ),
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
        Container(
          margin: isDesktop ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: 24),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFF1F5F9)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Project Title
              const Text(
                'Skyline Appartments',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF475569),
                  fontFamily: 'Manrope',
                ),
              ),
              const SizedBox(height: 8),
              // Location
              const Row(
                children: [
                  Icon(Icons.location_on_outlined, size: 16, color: Colors.grey),
                  SizedBox(width: 6),
                  Text(
                    'Trivandrum, Kerala',
                    style: TextStyle(fontSize: 13, color: Colors.grey, fontFamily: 'Manrope'),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // "Today" label with vertical line — positioned using Align
              LayoutBuilder(
                builder: (context, constraints) {
                  final double markerX = constraints.maxWidth * 0.65;
                  return Padding(
                    padding: EdgeInsets.only(left: markerX),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Vertical line
                        Container(
                          width: 1,
                          height: 80, // extends from text down to touch progress bar
                          color: const Color(0xFFB0BEC5),
                        ),
                        const SizedBox(width: 8),
                        // Today text
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Today',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                                fontWeight: FontWeight.w500,
                                fontFamily: 'Manrope',
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              '16/10/2026',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1E293B),
                                fontFamily: 'Manrope',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),

              // Progress bar (overlaps the bottom of the vertical line)
              Transform.translate(
                offset: const Offset(0, -42), // pull bar up so vertical line touches it
                child: SizedBox(
                  height: 48,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _ProjectProgressBarPainter(
                      progress: 0.60,
                    ),
                  ),
                ),
              ),

              // Start Date / End Date row
              Transform.translate(
                offset: const Offset(0, -34), // account for the bar shift
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _DateColumn(label: 'Start Date', date: '16/09/2026'),
                    _DateColumn(label: 'End Date', date: '16/12/2026', isEnd: true),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _circleNavButton(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Icon(icon, size: 20, color: Colors.grey[700]),
    );
  }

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
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Analytics History',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                fontFamily: 'Manrope',
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 280,
            child: Row(
              children: [
                // Y-axis labels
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
                // Chart area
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
                      // X-axis labels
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

  Widget _buildTeamSection({bool isDesktop = false}) {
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
          const Text(
            'Team',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              fontFamily: 'Manrope',
            ),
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
              if (isDesktop)
                Container(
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
                )
              else
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B1C1E),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 20),
                ),
            ],
          ),
          const SizedBox(height: 16),
          // Scrollable team member list
          if (isDesktop)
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
                  height: 450,
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    children: [
                      _buildTeamMemberRow(),
                      _buildTeamMemberRow(),
                      _buildTeamMemberRow(),
                      _buildTeamMemberRow(),
                      _buildTeamMemberRow(),
                    ],
                  ),
                ),
              ],
            )
          else
            SizedBox(
              height: 650,
              child: ListView(
                physics: const BouncingScrollPhysics(),
                children: [
                  _buildTeamMemberCard(),
                  const SizedBox(height: 12),
                  _buildTeamMemberCard(),
                  const SizedBox(height: 12),
                  _buildTeamMemberCard(),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTeamMemberRow() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9))),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Name column (expanded flex 3)
          Expanded(
            flex: 3,
            child: Row(
              children: [
                ClipOval(
                  child: Image.network(
                    'https://images.unsplash.com/photo-1494790108377-be9c29b29330?q=80&w=1974&auto=format&fit=crop',
                    width: 36,
                    height: 36,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text('John Smith', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                          const SizedBox(width: 4),
                          Text('(#S001)', style: TextStyle(color: Colors.grey, fontSize: 10)),
                        ],
                      ),
                      Text('+91 9867878789', style: TextStyle(color: Colors.grey, fontSize: 10)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Year column
          const Expanded(
            flex: 1,
            child: Text('2014', 
              style: TextStyle(color: Colors.black87, fontSize: 11, fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          // Wage column
          const Expanded(
            flex: 1,
            child: Text('₹150/day', 
              style: TextStyle(color: Colors.black87, fontSize: 11, fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          // Location column
          const Expanded(
            flex: 1,
            child: Text('Trivandrum, Kerala', 
              style: TextStyle(color: Colors.black87, fontSize: 11, fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
          // Services column
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Carpentry', 
                  style: TextStyle(color: Colors.black87, fontSize: 10, fontWeight: FontWeight.w500),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                const Text('Construction', 
                  style: TextStyle(color: Colors.black87, fontSize: 10, fontWeight: FontWeight.w500),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                Text('+1 more', style: TextStyle(color: Colors.grey[500], fontSize: 10)),
              ],
            ),
          ),
          // Action column
          const SizedBox(
            width: 30,
            child: Icon(Icons.more_vert, color: Colors.grey, size: 18),
          ),
        ],
      ),
    );
  }

  Widget _buildTeamMemberCard() {
    return Container(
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
              // Circular profile image
              ClipOval(
                child: Image.network(
                  'https://images.unsplash.com/photo-1494790108377-be9c29b29330?q=80&w=1974&auto=format&fit=crop',
                  width: 48,
                  height: 48,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text('John Smith', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                        const SizedBox(width: 4),
                        Text('(#S001)', style: TextStyle(color: Colors.grey[500], fontSize: 13)),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text('+91 9867878789', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _memberInfoRow(Icons.location_on_outlined, 'Kazhakootam'),
          _memberInfoRow(Icons.phone_outlined, '+91 9876543210'),
          _memberInfoRow(Icons.near_me_outlined, '15 km radius'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _skillChip('Carpentry'),
              _skillChip('Construction'),
              _skillChip('+1 more', isGhost: true),
            ],
          ),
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
                  const Text('₹150/day', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                ],
              ),
              Row(
                children: [
                  Icon(Icons.calendar_today_outlined, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text('Since 2018', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                ],
              ),
            ],
          ),
        ],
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
          Text(text, style: TextStyle(color: Colors.grey[800], fontSize: 13)),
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
          const Text('Earnings Overview', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 20),
          Wrap( // Replaced Row with Wrap to prevent horizontal overflow
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              const Text('₹1,25,000', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
              Text(' / 2,40,000', style: TextStyle(fontSize: 14, color: Colors.grey[400])),
            ],
          ),
          const SizedBox(height: 30),
          if (isDesktop)
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      _earningsListItem('Helper', '121'),
                      _earningsListItem('Painter', '121'),
                      _earningsListItem('Carpenter', '121'),
                      _earningsListItem('Electrician', '121'),
                    ],
                  ),
                ),
                const SizedBox(width: 40),
                SizedBox(
                  width: 140,
                  height: 140,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        size: const Size(140, 140),
                        painter: _CircularGaugePainter(),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('249', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
                          Text('Total Works', style: TextStyle(fontSize: 10, color: Colors.grey)),
                        ],
                      ),
                    ],
                  ),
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
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CustomPaint(
                          size: const Size(180, 180),
                          painter: _CircularGaugePainter(),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('249', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
                            Text('Total Works', style: TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                _earningsListItem('Helper', '121'),
                _earningsListItem('Painter', '121'),
                _earningsListItem('Carpenter', '121'),
                _earningsListItem('Electrician', '121'),
              ],
            ),
        ],
      ),
    );
  }

  Widget _earningsListItem(String label, String count) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14, color: Color(0xFF475569))),
          Text(count, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildProjectHistory({bool isDesktop = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: isDesktop ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: const Text('Project History', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800), overflow: TextOverflow.ellipsis)),
              TextButton(onPressed: () {}, child: const Text('View All', style: TextStyle(color: Color(0xFF7B61FF)))),
            ],
          ),
        ),
        _historyItem('Skyline Apartments', 'Trivandrum', isDesktop),
        _historyItem('Skyline Apartments', 'Trivandrum', isDesktop),
        _historyItem('Skyline Appartments', 'Trivandrum', isDesktop),
        _historyItem('Skyline Apartments', 'Trivandrum', isDesktop),
        _historyItem('Skyline Apartments', 'Trivandrum', isDesktop),
      ],
    );
  }

  Widget _historyItem(String title, String location, bool isDesktop) {
    return Padding(
      padding: isDesktop ? const EdgeInsets.only(bottom: 12) : const EdgeInsets.fromLTRB(24, 0, 24, 12),
      child: InkWell(
        onTap: () {
          // TODO: Navigate to project details
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFF1F5F9)),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?q=80&w=2070&auto=format&fit=crop',
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.location_on, size: 12, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(location, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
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

class _StatCard extends StatelessWidget {
  final String title;
  final String count;
  final String trend;
  final Color chartColor;

  const _StatCard({
    required this.title,
    required this.count,
    required this.trend,
    required this.chartColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min, // Ensure it doesn't take unnecessary space
        children: [
          Text(title, style: TextStyle(fontSize: 12, color: Colors.grey[500], fontWeight: FontWeight.w500)),
          const SizedBox(height: 8), // Replaced Spacer with fixed space
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(count, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 40, // Fixed height for chart area
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // "+2%" annotation
                      Positioned(
                        top: -12,
                        right: 0,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.arrow_upward, size: 10, color: chartColor),
                            const SizedBox(width: 1),
                            Text(
                              '+2%',
                              style: TextStyle(fontSize: 10, color: chartColor, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _MiniChartPainter(color: chartColor),
                        ),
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
    );
  }
}

class _DateColumn extends StatelessWidget {
  final String label;
  final String date;
  final bool isHighlighed;
  final bool isEnd;

  const _DateColumn({
    required this.label,
    required this.date,
    this.isHighlighed = false,
    this.isEnd = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: isEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[500], fontWeight: FontWeight.w500)),
        const SizedBox(height: 4),
        Text(date, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF1E293B))),
      ],
    );
  }
}

class _ProjectProgressBarPainter extends CustomPainter {
  final double progress;

  _ProjectProgressBarPainter({
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final RRect barRect = RRect.fromLTRBR(0, 0, size.width, size.height, const Radius.circular(24));
    
    // 1. Background + Hatch pattern
    final Paint hatchPaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;
    
    canvas.save();
    canvas.clipRRect(barRect);
    canvas.drawRRect(barRect, Paint()..color = const Color(0xFFF1F5F9));
    
    const double spacing = 5.0;
    for (double i = -size.height; i < size.width + size.height; i += spacing) {
      canvas.drawLine(
        Offset(i, size.height),
        Offset(i + size.height, 0),
        hatchPaint,
      );
    }
    canvas.restore();

    // 2. Dark progress pill
    final RRect progressRRect = RRect.fromLTRBR(
      0, 0, size.width * progress, size.height, const Radius.circular(24),
    );
    canvas.drawRRect(progressRRect, Paint()..color = const Color(0xFF111111));

    // 3. Text on progress pill
    final TextPainter tp = TextPainter(
      text: const TextSpan(
        text: '60 % Completed',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 13,
          fontFamily: 'Manrope',
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, Offset(24, (size.height - tp.height) / 2));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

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

    // 1. Draw gradient fill underneath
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

    // 2. Draw the line stroke
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _AreaChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Dashed horizontal grid lines
    final dashPaint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..strokeWidth = 1;

    const rows = 6;
    final rowH = size.height / rows;
    for (var i = 0; i <= rows; i++) {
      final y = i * rowH;
      _drawDashedLine(canvas, Offset(0, y), Offset(size.width, y), dashPaint);
    }

    // --- Primary data line (purple) ---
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

    // Fill under primary line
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

    // Draw primary line
    final primaryLinePaint = Paint()
      ..color = const Color(0xFF9B8CE0)
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke;
    canvas.drawPath(primaryPath, primaryLinePaint);

    // --- Secondary data line (grey) ---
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

    // --- Vertical indicator line + pin dot (around Thu / 60%) ---
    final indicatorX = size.width * 0.60;
    final indicatorTopY = size.height * 0.25;

    final indicatorPaint = Paint()
      ..color = const Color(0xFF334155)
      ..strokeWidth = 2;
    canvas.drawLine(Offset(indicatorX, indicatorTopY), Offset(indicatorX, size.height), indicatorPaint);

    // Outer circle
    canvas.drawCircle(
      Offset(indicatorX, indicatorTopY),
      8,
      Paint()..color = const Color(0xFF334155),
    );
    // Inner white circle
    canvas.drawCircle(
      Offset(indicatorX, indicatorTopY),
      4,
      Paint()..color = Colors.white,
    );
    // Inner black dot
    canvas.drawCircle(
      Offset(indicatorX, indicatorTopY),
      2,
      Paint()..color = const Color(0xFF334155),
    );
  }

  void _drawDashedLine(Canvas canvas, Offset start, Offset end, Paint paint) {
    const dashWidth = 6.0;
    const dashSpace = 4.0;
    final dx = end.dx - start.dx;
    final totalLen = dx;
    var drawn = 0.0;
    while (drawn < totalLen) {
      final segEnd = (drawn + dashWidth).clamp(0.0, totalLen);
      canvas.drawLine(
        Offset(start.dx + drawn, start.dy),
        Offset(start.dx + segEnd, start.dy),
        paint,
      );
      drawn += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CircularGaugePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2;

    const totalTicks = 60;
    const activeTicks = 45;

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
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
