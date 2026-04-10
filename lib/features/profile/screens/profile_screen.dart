import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;
    final role = user?.role ?? 'FIRM';

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 800) {
          return _buildDesktopLayout(context, role, user?.email, user?.fullName);
        } else {
          return _buildMobileLayout(context, role, user?.email, user?.fullName);
        }
      },
    );
  }

  // ─────────────────────────────────────────────
  // DESKTOP LAYOUT
  // ─────────────────────────────────────────────
  Widget _buildDesktopLayout(BuildContext context, String role, String? email, String? name) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDesktopTopBar(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 40),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(Icons.arrow_back, color: Color(0xFF94A3B8), size: 24),
                      ),
                      const SizedBox(height: 40),
                      _buildDesktopHeader(context, role, email, name),
                      const SizedBox(height: 24),
                      ..._buildDesktopSections(role, email, name),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopTopBar() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9)))),
      child: Image.asset('assets/images/kallisto_logo.png', height: 18, alignment: Alignment.centerLeft),
    );
  }

  Widget _buildDesktopHeader(BuildContext context, String role, String? email, String? name) {
    final isFirm = role == 'FIRM';
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Row(
        children: [
          _buildAvatar(role),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isFirm ? 'kallisto' : (name ?? 'Alexa Mathew'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                Text(email ?? 'hello@kallisto.com', style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
                const Text('+91 9876543210', style: TextStyle(fontSize: 13, color: Color(0xFF64748B))),
              ],
            ),
          ),
          _buildEditButton(context, false),
        ],
      ),
    );
  }

  List<Widget> _buildDesktopSections(String role, String? email, String? name) {
    if (role == 'FIRM') {
      return [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildSection(Icons.library_books_outlined, 'Basic information', _buildFirmBasicInfo(false))),
            const SizedBox(width: 24),
            Expanded(child: _buildSection(Icons.contact_mail_outlined, 'Contact Details', _buildContactDetails(email, false))),
          ],
        ),
        const SizedBox(height: 24),
        _buildSection(Icons.location_on_outlined, 'Business Location', _buildBusinessLocation(false)),
      ];
    } else if (role == 'LABOUR_CONTRACTOR') {
      return [
        _buildSection(Icons.work_outline, 'Work Information', [_buildWorkInfoGrid()]),
        const SizedBox(height: 24),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildSection(Icons.person_outline, 'Personal Information', _buildPersonalInfo(name, email, false))),
            const SizedBox(width: 24),
            Expanded(child: _buildSection(Icons.location_on_outlined, 'Address information', _buildAddressInfo(false))),
          ],
        ),
      ];
    } else {
      return [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildSection(Icons.person_outline, 'Personal Information', _buildPersonalInfo(name, email, false))),
            const SizedBox(width: 24),
            Expanded(child: _buildSection(Icons.location_on_outlined, 'Address information', _buildAddressInfo(false))),
          ],
        ),
      ];
    }
  }

  // ─────────────────────────────────────────────
  // MOBILE LAYOUT
  // ─────────────────────────────────────────────
  Widget _buildMobileLayout(BuildContext context, String role, String? email, String? name) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Profile', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w800, fontSize: 16)),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Column(
          children: [
            _buildMobileHeader(context, role, email, name),
            const SizedBox(height: 32),
            ..._buildMobileSections(role, email, name),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileHeader(BuildContext context, String role, String? email, String? name) {
    final isFirm = role == 'FIRM';
    return Column(
      children: [
        _buildAvatar(role),
        const SizedBox(height: 16),
        Text(isFirm ? 'Kallisto' : (name ?? 'Alexa Mathew'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(email ?? 'alex.johnson@example.com', style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
        const SizedBox(height: 4),
        const Text('+91 9876543210', style: TextStyle(fontSize: 13, color: Color(0xFF64748B))),
        const SizedBox(height: 20),
        SizedBox(width: 180, child: _buildEditButton(context, true)),
      ],
    );
  }

  List<Widget> _buildMobileSections(String role, String? email, String? name) {
    if (role == 'FIRM') {
      return [
        _buildSection(Icons.library_books_outlined, 'Basic Information', _buildFirmBasicInfo(true)),
        const SizedBox(height: 16),
        _buildSection(Icons.contact_mail_outlined, 'Contact Details', _buildContactDetails(email, true)),
        const SizedBox(height: 16),
        _buildSection(Icons.location_on_outlined, 'Business Location', _buildBusinessLocation(true)),
      ];
    } else if (role == 'LABOUR_CONTRACTOR') {
      return [
        _buildSection(Icons.person_outline, 'Personal Information', _buildPersonalInfo(name, email, true)),
        const SizedBox(height: 16),
        _buildSection(Icons.work_outline, 'Work Information', [_buildWorkInfoGrid()]),
        const SizedBox(height: 16),
        _buildSection(Icons.location_on_outlined, 'Address information', _buildAddressInfo(true)),
      ];
    } else {
      return [
        _buildSection(Icons.person_outline, 'Personal Information', _buildPersonalInfo(name, email, true)),
        const SizedBox(height: 16),
        _buildSection(Icons.location_on_outlined, 'Address information', _buildAddressInfo(true)),
      ];
    }
  }

  // ─────────────────────────────────────────────
  // COMMON WIDGETS
  // ─────────────────────────────────────────────
  Widget _buildAvatar(String role) {
    final initials = (role == 'FIRM' ? 'K' : 'AM');
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(color: const Color(0xFF3B0B59), borderRadius: BorderRadius.circular(12)),
          alignment: Alignment.center,
          child: Text(initials, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
        ),
        Container(
          padding: const EdgeInsets.all(2),
          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          child: const Icon(Icons.camera_alt_outlined, size: 14, color: Color(0xFF94A3B8)),
        ),
      ],
    );
  }

  Widget _buildEditButton(BuildContext context, bool isMobile) {
    return OutlinedButton.icon(
      onPressed: () => context.push('/edit-profile'),
      icon: const Icon(Icons.edit_outlined, size: 15),
      label: const Text('Edit Profile'),
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFF64748B),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
        padding: EdgeInsets.symmetric(vertical: isMobile ? 12 : 16, horizontal: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildSection(IconData icon, String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFF1F5F9))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: const Color(0xFF64748B)),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 24),
          ...children,
        ],
      ),
    );
  }

  List<Widget> _buildFirmBasicInfo(bool isMobile) => [
    _buildInfoItem('ORGANIZATION NAME', 'Kallisto', isMobile),
    _buildInfoItem('REGISTRATION NUMBER', 'REG-12456789', isMobile),
    _buildInfoItem('GST NUMBER', '29ABCDE1234F2Z5', isMobile),
  ];

  List<Widget> _buildContactDetails(String? email, bool isMobile) => [
    _buildInfoItem('EMAIL ADDRESS', email ?? 'hello@kallisto.com', isMobile),
    _buildInfoItem('OFFICE PHONE NUMBER', '+91 9876543210', isMobile),
  ];

  List<Widget> _buildBusinessLocation(bool isMobile) => [
    _buildInfoItem('OFFICE ADDRESS', 'Technopark Phase 1, Trivandrum, Kerala - 695001', isMobile),
    _buildInfoItem('SERVICE RADIUS', '20 KM', isMobile),
    const SizedBox(height: 16),
    _buildMapPreview(),
  ];

  List<Widget> _buildPersonalInfo(String? name, String? email, bool isMobile) => [
    _buildInfoItem('FULL NAME', name ?? 'Alexa Mathew', isMobile),
    _buildInfoItem('PAN NUMBER', 'ABCDE1234F', isMobile),
    _buildInfoItem('EMAIL ADDRESS', email ?? 'hello@kallisto.com', isMobile),
    _buildInfoItem('PHONE NUMBER', '+91 9876543210', isMobile),
  ];

  List<Widget> _buildAddressInfo(bool isMobile) => [
    _buildInfoItem('ADDRESS', 'Technopark Phase 1, Trivandrum, Kerala - 695001', isMobile),
    _buildInfoItem('CITY / DISTRICT', 'Trivandrum', isMobile),
    _buildInfoItem('STATE', 'Kerala', isMobile),
    _buildInfoItem('SERVICE RADIUS', '20 KM', isMobile),
    const SizedBox(height: 16),
    _buildMapPreview(),
  ];

  Widget _buildWorkInfoGrid() {
    return LayoutBuilder(builder: (c, co) {
      final double itemWidth = (co.maxWidth - 16) / 2;
      return Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          _buildStatCard(Icons.engineering_outlined, 'WORKERS', '25', itemWidth),
          _buildStatCard(Icons.workspace_premium_outlined, 'EXPERIENCE', '8 Years', itemWidth),
          _buildStatCard(Icons.history_outlined, 'WORKING SINCE', '2016', itemWidth),
          _buildStatCard(Icons.assignment_outlined, 'PROJECTS', '44', itemWidth),
        ],
      );
    });
  }

  Widget _buildInfoItem(String label, String value, bool isMobile) {
    if (isMobile) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 3, child: Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8), fontWeight: FontWeight.w700, letterSpacing: 0.5))),
            Expanded(flex: 4, child: Text(value, textAlign: TextAlign.right, style: const TextStyle(fontSize: 12, color: Colors.black, fontWeight: FontWeight.w500))),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 9, color: Color(0xFF94A3B8), fontWeight: FontWeight.w700, letterSpacing: 0.5)),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontSize: 13, color: Colors.black, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildStatCard(IconData icon, String label, String value, double width) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(border: Border.all(color: const Color(0xFFF1F5F9)), borderRadius: BorderRadius.circular(8)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 12, color: const Color(0xFFEAB308)),
              const SizedBox(width: 4),
              Text(label, style: const TextStyle(fontSize: 9, color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }

  Widget _buildMapPreview() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24),
      decoration: BoxDecoration(color: const Color(0xFFFAF5FF), borderRadius: BorderRadius.circular(8)),
      child: Column(
        children: [
          const Icon(Icons.location_on, color: Colors.blue, size: 24),
          const SizedBox(height: 8),
          const Text('Service Area Map Preview', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
          Text('Interactive map visualization', style: TextStyle(fontSize: 10, color: Colors.grey[500])),
        ],
      ),
    );
  }
}
