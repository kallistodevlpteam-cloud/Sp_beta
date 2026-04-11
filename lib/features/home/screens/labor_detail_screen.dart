import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../home/widgets/labour_contractor_drawer.dart';
import '../../../core/widgets/app_top_bar.dart';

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
          drawer: isDesktop ? null : const LabourContractorDrawer(activeItem: 'Labors'),
          body: Row(
            children: [
              if (isDesktop)
                const LabourContractorDrawer(
                  activeItem: 'Labors',
                  isSidebar: true,
                ),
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
                            _buildHeader(context),
                            const SizedBox(height: 32),
                            if (isDesktop)
                              _buildDesktopLayout()
                            else
                              _buildMobileLayout(),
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

  Widget _buildHeader(BuildContext context) {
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
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.more_vert, color: Color(0xFF64748B)),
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

  Widget _buildDesktopLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left Column
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildProfileCard(),
              const SizedBox(height: 24),
              _buildServicesCard(),
              const SizedBox(height: 32),
              const Text(
                'Assigned Projects',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1E293B),
                  fontFamily: 'Manrope',
                ),
              ),
              const SizedBox(height: 16),
              _buildProjectCard('Skyline Apartment (#PRJ001)', 'Trivandrum, Kerala', 'In Progress'),
              const SizedBox(height: 16),
              _buildProjectCard('Skyline Apartment (#PRJ001)', 'Trivandrum, Kerala', 'In Progress'),
              const SizedBox(height: 16),
              _buildProjectCard('Skyline Apartment (#PRJ001)', 'Trivandrum, Kerala', 'Completed', isCompleted: true),
            ],
          ),
        ),
        const SizedBox(width: 32),
        // Right Column
        Expanded(
          flex: 1,
          child: Column(
            children: [
              _buildQuickStats(),
              const SizedBox(height: 24),
              _buildNotesSection(),
              const SizedBox(height: 24),
              _buildActivityLog(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout() {
    return Column(
      children: [
        _buildProfileCard(isMobile: true),
        const SizedBox(height: 24),
        _buildServicesCard(isMobile: true),
        const SizedBox(height: 24),
        _buildQuickStats(isRow: true),
        const SizedBox(height: 32),
        const Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Assigned Projects',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1E293B),
              fontFamily: 'Manrope',
            ),
          ),
        ),
        const SizedBox(height: 16),
        _buildProjectCard('Skyline Apartment (#PRJ001)', 'Trivandrum, Kerala', 'In Progress', isMobile: true),
        const SizedBox(height: 16),
        _buildProjectCard('Skyline Apartment (#PRJ001)', 'Trivandrum, Kerala', 'In Progress', isMobile: true),
        const SizedBox(height: 24),
        _buildNotesSection(),
        const SizedBox(height: 24),
        _buildActivityLog(),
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
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  'https://images.unsplash.com/photo-1544005313-94ddf0286df2?q=80&w=150&auto=format&fit=crop',
                  width: isMobile ? 80 : 100,
                  height: isMobile ? 80 : 100,
                  fit: BoxFit.cover,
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
                            'Alexa Mathew',
                            style: TextStyle(fontSize: isMobile ? 18 : 20, fontWeight: FontWeight.w800, color: const Color(0xFF1E293B)),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '(#S001)',
                          style: TextStyle(fontSize: 12, color: Colors.grey[500], fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      '+91 9867878789',
                      style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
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
                _profileStatMobile(Icons.folder_open_outlined, '10 yrs / 50+ projects'),
                _profileStatMobile(Icons.location_on_outlined, 'Kochi / Kerala'),
                _profileStatMobile(Icons.anchor_outlined, '15 KM radius'),
                _profileStatMobile(Icons.payments_outlined, '₹150 / day'),
                _profileStatMobile(Icons.star, '4.8 / 5.0', iconColor: Colors.amber),
              ],
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _profileStat('Experience', '10 years / 50+ projects'),
                _profileStat('Location', 'Kochi, Kerala'),
                _profileStat('Wage', '₹150 / day'),
                _profileStat('Service Radius', '15 Km'),
                _profileStat('Rating', '4.8 / 5.0', isRating: true),
              ],
            ),
        ],
      ),
    );
  }

  Widget _profileStatMobile(IconData icon, String value, {Color iconColor = Colors.grey}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 16, color: iconColor),
          const SizedBox(width: 16),
          Text(
            value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF475569), fontFamily: 'Manrope'),
          ),
        ],
      ),
    );
  }

  Widget _profileStat(String label, String value, {bool isRating = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8), fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            if (isRating) const Icon(Icons.star, color: Colors.amber, size: 14),
            if (isRating) const SizedBox(width: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF1E293B)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildServicesCard({bool isMobile = false}) {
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
          if (isMobile)
            Column(
              children: [
                _serviceItem(Icons.brush_outlined, 'Carpentry'),
                const SizedBox(height: 16),
                _serviceItem(Icons.architecture_outlined, 'Construction'),
                const SizedBox(height: 16),
                _serviceItem(Icons.plumbing_outlined, 'Plumbing'),
                const SizedBox(height: 16),
                _serviceItem(Icons.lightbulb_outline, 'Electrical'),
              ],
            )
          else
            Row(
              children: [
                _serviceItem(Icons.build_outlined, 'Carpentry'),
                const SizedBox(width: 32),
                _serviceItem(Icons.nature_outlined, 'Construction'),
                const SizedBox(width: 32),
                _serviceItem(Icons.plumbing_outlined, 'Plumbing'),
                const SizedBox(width: 32),
                _serviceItem(Icons.lightbulb_outline, 'Electrical'),
              ],
            ),
        ],
      ),
    );
  }

  Widget _serviceItem(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFFEA580C)),
        const SizedBox(width: 16),
        Text(
          label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1E293B), fontFamily: 'Manrope'),
        ),
      ],
    );
  }

  Widget _buildProjectCard(String title, String location, String status, {bool isCompleted = false, bool isMobile = false}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: isMobile 
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?q=80&w=150&auto=format&fit=crop',
                      width: 70,
                      height: 70,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                         Text(
                          title,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1E293B)),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          '(#PRJ001)',
                          style: TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.location_on_outlined, color: Colors.grey, size: 14),
                            const SizedBox(width: 4),
                            Text(location, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: isCompleted ? const Color(0xFFFDF2F8) : const Color(0xFFFFF7ED),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            status,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: isCompleted ? const Color(0xFFDB2777) : const Color(0xFFEA580C),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _projectDetail('Role :', 'Carpenter', isMobile: true),
              const SizedBox(height: 8),
              _projectDetail('Duration:', 'Jan 2026 - Present', isMobile: true),
              const SizedBox(height: 8),
              _projectDetail('Wage:', '₹150 / day', isMobile: true),
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?q=80&w=150&auto=format&fit=crop',
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1E293B)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: isCompleted ? const Color(0xFFFDF2F8) : const Color(0xFFFFF7ED),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            status,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: isCompleted ? const Color(0xFFDB2777) : const Color(0xFFEA580C),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, color: Colors.grey, size: 14),
                        const SizedBox(width: 4),
                        Text(location, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _projectDetail('Role :', 'Carpenter'),
                        const SizedBox(width: 24),
                        _projectDetail('Duration:', 'Jan 2026 - Present'),
                        const SizedBox(width: 24),
                        _projectDetail('Wage:', '₹150 / day'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
    );
  }

  Widget _projectDetail(String label, String value, {bool isMobile = false}) {
    return Row(
      children: [
         Icon(label.contains('Role') ? Icons.person_outline : (label.contains('Duration') ? Icons.calendar_today_outlined : Icons.payments_outlined), size: 14, color: Colors.grey),
         const SizedBox(width: 12),
         Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey, fontFamily: 'Manrope')),
         const SizedBox(width: 12),
         Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF1E293B), fontFamily: 'Manrope')),
      ],
    );
  }

  Widget _buildQuickStats({bool isRow = false}) {
    final List<Map<String, String>> stats = [
      {'label': 'Projects Worked', 'value': '12'},
      {'label': 'Ongoing Jobs', 'value': '2'},
      {'label': 'Completed Jobs', 'value': '10'},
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

  Widget _buildNotesSection() {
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
          const Text(
            'Notes & Remarks',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF1E293B)),
          ),
          const SizedBox(height: 24),
          _noteItem('Admin', 'Reliable worker. Preferred for carpentry tasks. Punctual and skilled.', const Color(0xFFFFFBEB), const Color(0xFFEA580C)),
          const SizedBox(height: 16),
          _noteItem('Site Supervisor', 'Good quality work. Completed Skyline phase 1 ahead of schedule.', const Color(0xFFFFFBEB), const Color(0xFFEA580C)),
        ],
      ),
    );
  }

  Widget _noteItem(String role, String note, Color bgColor, Color iconColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.push_pin, size: 14, color: iconColor),
              const SizedBox(width: 8),
              Text(
                role,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF1E293B)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '"$note"',
            style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityLog() {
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
          const Text(
            'Activity Log',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF1E293B)),
          ),
          const SizedBox(height: 24),
          _activityItem('Wage updated to ₹150/day', 'Feb 1, 2026 , 10:05 AM', const Color(0xFF421D5E)),
          _activityLine(),
          _activityItem('Service "Plumbing" added to profile', 'Feb 1, 2026 , 10:00 AM', Colors.amber),
          _activityLine(),
          _activityItem('Wage updated to ₹150/day', 'Feb 1, 2026 , 10:05 AM', const Color(0xFF421D5E)),
        ],
      ),
    );
  }

  Widget _activityItem(String title, String time, Color dotColor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 4),
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF1E293B)),
              ),
              const SizedBox(height: 4),
              Text(
                time,
                style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _activityLine() {
    return Container(
      margin: const EdgeInsets.only(left: 3.5),
      width: 1,
      height: 24,
      color: const Color(0xFFF1F5F9),
    );
  }
}
