import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../core/providers/auth_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch profile data on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().fetchProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;
    final profile = authProvider.profileData;
    final role = user?.role ?? 'INDIVIDUAL';
    final isLoading = authProvider.isLoading;

    if (isLoading && profile == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Color(0xFF3B0B59))),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 800) {
          return _buildDesktopLayout(context, role, user?.email, profile);
        } else {
          return _buildMobileLayout(context, role, user?.email, profile);
        }
      },
    );
  }

  // ─────────────────────────────────────────────
  // DESKTOP LAYOUT
  // ─────────────────────────────────────────────
  Widget _buildDesktopLayout(BuildContext context, String role, String? email, Map<String, dynamic>? profile) {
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
                      _buildDesktopHeader(context, role, email, profile),
                      const SizedBox(height: 24),
                      ..._buildDesktopSections(role, email, profile),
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

  Widget _buildDesktopHeader(BuildContext context, String role, String? email, Map<String, dynamic>? profile) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    String name = profile?['fullName'] ??
                  profile?['orgName'] ??
                  profile?['contractorName'] ??
                  authProvider.user?.fullName ??
                  'Member';
    String phone = profile?['contactNumber'] ?? 'Not provided';
    
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Row(
        children: [
          _buildAvatar(role, name, avatarUrl: profile?['avatarUrl']),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                Text(email ?? 'No email', style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
                Text(phone, style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
              ],
            ),
          ),
          _buildEditButton(context, false),
        ],
      ),
    );
  }

  List<Widget> _buildDesktopSections(String role, String? email, Map<String, dynamic>? profile) {
    if (role == 'FIRM' || role == 'sp_organisation') {
      return [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildSection(Icons.library_books_outlined, 'Basic information', _buildFirmBasicInfo(profile, false))),
            const SizedBox(width: 24),
            Expanded(child: _buildSection(Icons.contact_mail_outlined, 'Contact Details', _buildContactDetails(email, profile, false))),
          ],
        ),
        const SizedBox(height: 24),
        _buildSection(Icons.location_on_outlined, 'Business Location', _buildBusinessLocation(profile, false)),
      ];
    } else if (role == 'LABOUR_CONTRACTOR' || role == 'sp_contractor') {
      return [
        _buildSection(Icons.work_outline, 'Work Information', [_buildWorkInfoGrid(profile)]),
        const SizedBox(height: 24),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildSection(Icons.person_outline, 'Personal Information', _buildPersonalInfo(profile, email, false))),
            const SizedBox(width: 24),
            Expanded(child: _buildSection(Icons.location_on_outlined, 'Address information', _buildAddressInfo(profile, false))),
          ],
        ),
      ];
    } else {
      return [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildSection(Icons.person_outline, 'Personal Information', _buildPersonalInfo(profile, email, false))),
            const SizedBox(width: 24),
            Expanded(child: _buildSection(Icons.location_on_outlined, 'Address information', _buildAddressInfo(profile, false))),
          ],
        ),
      ];
    }
  }

  // ─────────────────────────────────────────────
  // MOBILE LAYOUT
  // ─────────────────────────────────────────────
  Widget _buildMobileLayout(BuildContext context, String role, String? email, Map<String, dynamic>? profile) {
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
            _buildMobileHeader(context, role, email, profile),
            const SizedBox(height: 32),
            ..._buildMobileSections(role, email, profile),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileHeader(BuildContext context, String role, String? email, Map<String, dynamic>? profile) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    String name = profile?['fullName'] ??
                  profile?['orgName'] ??
                  profile?['contractorName'] ??
                  authProvider.user?.fullName ??
                  'Member';
    String phone = profile?['contactNumber'] ?? 'Not provided';

    return Column(
      children: [
        _buildAvatar(role, name, avatarUrl: profile?['avatarUrl']),
        const SizedBox(height: 16),
        Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(email ?? 'No email', style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
        const SizedBox(height: 4),
        Text(phone, style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
        const SizedBox(height: 20),
        SizedBox(width: 180, child: _buildEditButton(context, true)),
      ],
    );
  }

  List<Widget> _buildMobileSections(String role, String? email, Map<String, dynamic>? profile) {
    if (role == 'FIRM' || role == 'sp_organisation') {
      return [
        _buildSection(Icons.library_books_outlined, 'Basic Information', _buildFirmBasicInfo(profile, true)),
        const SizedBox(height: 16),
        _buildSection(Icons.contact_mail_outlined, 'Contact Details', _buildContactDetails(email, profile, true)),
        const SizedBox(height: 16),
        _buildSection(Icons.location_on_outlined, 'Business Location', _buildBusinessLocation(profile, true)),
      ];
    } else if (role == 'LABOUR_CONTRACTOR' || role == 'sp_contractor') {
      return [
        _buildSection(Icons.person_outline, 'Personal Information', _buildPersonalInfo(profile, email, true)),
        const SizedBox(height: 16),
        _buildSection(Icons.work_outline, 'Work Information', [_buildWorkInfoGrid(profile)]),
        const SizedBox(height: 16),
        _buildSection(Icons.location_on_outlined, 'Address information', _buildAddressInfo(profile, true)),
      ];
    } else {
      return [
        _buildSection(Icons.person_outline, 'Personal Information', _buildPersonalInfo(profile, email, true)),
        const SizedBox(height: 16),
        _buildSection(Icons.location_on_outlined, 'Address information', _buildAddressInfo(profile, true)),
      ];
    }
  }

  // ─────────────────────────────────────────────
  // COMMON WIDGETS
  // ─────────────────────────────────────────────
  Widget _buildAvatar(String role, String name, {String? avatarUrl}) {
    final initials = name.isNotEmpty ? name[0].toUpperCase() : 'U';
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: const Color(0xFF3B0B59),
        borderRadius: BorderRadius.circular(12),
        image: avatarUrl != null
            ? DecorationImage(image: NetworkImage(avatarUrl), fit: BoxFit.cover)
            : null,
      ),
      alignment: Alignment.center,
      child: avatarUrl == null
          ? Text(initials, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold))
          : null,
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

  List<Widget> _buildFirmBasicInfo(Map<String, dynamic>? profile, bool isMobile) => [
    _buildInfoItem('ORGANIZATION NAME', profile?['orgName'] ?? 'Not set', isMobile),
    _buildInfoItem('REGISTRATION NUMBER', profile?['regNo'] ?? 'Not set', isMobile),
    _buildInfoItem('GST NUMBER', profile?['gstNo'] ?? 'Not set', isMobile),
  ];

  List<Widget> _buildContactDetails(String? email, Map<String, dynamic>? profile, bool isMobile) => [
    _buildInfoItem('EMAIL ADDRESS', email ?? 'No email', isMobile),
    _buildInfoItem('OFFICE PHONE NUMBER', profile?['contactNumber'] ?? 'Not set', isMobile),
  ];

  List<Widget> _buildBusinessLocation(Map<String, dynamic>? profile, bool isMobile) => [
    _buildInfoItem('OFFICE ADDRESS', profile?['address'] ?? 'Not set', isMobile),
    _buildInfoItem('SERVICE RADIUS', profile?['radius'] ?? 'Not set', isMobile),
    const SizedBox(height: 16),
    _buildMapPreview(profile),
  ];

  List<Widget> _buildPersonalInfo(Map<String, dynamic>? profile, String? email, bool isMobile) {
    String name = profile?['fullName'] ?? profile?['contractorName'] ?? 'Member';
    return [
      _buildInfoItem('FULL NAME', name, isMobile),
      _buildInfoItem('PAN NUMBER', profile?['panNumber'] ?? 'Not set', isMobile),
      _buildInfoItem('EMAIL ADDRESS', email ?? 'No email', isMobile),
      _buildInfoItem('PHONE NUMBER', profile?['contactNumber'] ?? 'Not set', isMobile),
    ];
  }

  List<Widget> _buildAddressInfo(Map<String, dynamic>? profile, bool isMobile) => [
    _buildInfoItem('ADDRESS', profile?['address'] ?? profile?['location'] ?? 'Not set', isMobile),
    _buildInfoItem('SERVICE RADIUS', profile?['radius'] ?? 'Not set', isMobile),
    const SizedBox(height: 16),
    _buildMapPreview(profile),
  ];

  Widget _buildWorkInfoGrid(Map<String, dynamic>? profile) {
    return LayoutBuilder(builder: (c, co) {
      final double itemWidth = (co.maxWidth - 16) / 2;
      return Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          _buildStatCard(Icons.engineering_outlined, 'WORKERS', '0', itemWidth),
          _buildStatCard(Icons.workspace_premium_outlined, 'ACCOUNT NO', '${profile?['accNo'] ?? '-'}', itemWidth),
          _buildStatCard(Icons.history_outlined, 'WORKING SINCE', '${profile?['since'] ?? '-'}', itemWidth),
          _buildStatCard(Icons.assignment_outlined, 'PROJECTS', '0', itemWidth),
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

  Widget _buildMapPreview(Map<String, dynamic>? profile) {
    final lat = double.tryParse(profile?['latitude']?.toString() ?? '');
    final lng = double.tryParse(profile?['longitude']?.toString() ?? '');

    if (lat == null || lng == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(color: const Color(0xFFFAF5FF), borderRadius: BorderRadius.circular(8)),
        child: Column(
          children: [
            const Icon(Icons.location_off, color: Colors.grey, size: 24),
            const SizedBox(height: 8),
            const Text('No Map Configured', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
            Text('Edit profile to add coordinate pin', style: TextStyle(fontSize: 10, color: Colors.grey)),
          ],
        ),
      );
    }

    return Stack(
      children: [
        Container(
          height: 200,
          width: double.infinity,
          decoration: BoxDecoration(color: const Color(0xFFFAF5FF), borderRadius: BorderRadius.circular(8)),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: IgnorePointer(
              child: GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: LatLng(lat, lng),
                  zoom: 14,
                ),
                markers: {
                  Marker(
                    markerId: const MarkerId('profile_loc'),
                    position: LatLng(lat, lng),
                  ),
                },
                zoomControlsEnabled: false,
                scrollGesturesEnabled: false,
                tiltGesturesEnabled: false,
                rotateGesturesEnabled: false,
                zoomGesturesEnabled: false,
                myLocationButtonEnabled: false,
                myLocationEnabled: false,
                mapToolbarEnabled: false,
              ),
            ),
          ),
        ),
        // Coordinate badge
        Positioned(
          bottom: 8,
          left: 8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.92),
              borderRadius: BorderRadius.circular(6),
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
            ),
            child: Text(
              '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}',
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Color(0xFF475569),
                fontFamily: 'Manrope',
              ),
            ),
          ),
        ),
      ],
    );
  }
}
