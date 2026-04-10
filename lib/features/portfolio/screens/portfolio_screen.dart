import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../home/widgets/app_drawer.dart';
import '../models/portfolio_project_model.dart';
import '../providers/portfolio_provider.dart';
import 'add_portfolio_project_screen.dart';

class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({super.key});

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  String _selectedCategory = 'All';
  final List<String> _categories = ['All', 'Residential', 'Commercial', 'Industrial'];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 1024;
        final isTablet = constraints.maxWidth > 700;
        final authProvider = Provider.of<AuthProvider>(context);
        final role = authProvider.user?.role ?? 'INDIVIDUAL';
        final homeRoute = role == 'FIRM' ? '/firm-home' : '/individual-home';

        final portfolioProvider = Provider.of<PortfolioProvider>(context);
        final projects = portfolioProvider.projects;

        return Scaffold(
          backgroundColor: const Color(0xFFFAFAFA),
          drawer: isDesktop ? null : AppDrawer(activeItem: 'Portfolio', homeRoute: homeRoute),
          floatingActionButton: !isDesktop ? FloatingActionButton(
            onPressed: () => context.push('/create-portfolio-project'),
            backgroundColor: Colors.black,
            shape: const CircleBorder(),
            child: const Icon(Icons.add, color: Colors.white, size: 28),
          ) : null,
          body: SafeArea(
            child: Row(
              children: [
                if (isDesktop)
                  AppDrawer(
                    activeItem: 'Portfolio',
                    isSidebar: true,
                    homeRoute: homeRoute,
                  ),
              Expanded(
                child: Column(
                  children: [
                    if (isDesktop) _buildDesktopTopBar() else _buildMobileTopBar(context),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(isDesktop ? 40 : 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTitleSection(isDesktop),
                            const SizedBox(height: 24),
                            if (isDesktop) _buildDesktopProfileCard() else _buildMobileProfileCard(),
                            const SizedBox(height: 24),
                            if (isDesktop) _buildDesktopSearchAndFilter() else _buildMobileSearchAndFilter(),
                            const SizedBox(height: 24),
                            _buildProjectGrid(isDesktop, isTablet, projects),
                            const SizedBox(height: 80), // Prevent FAB overlap
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

  // ─────────────────────────────────────────────
  // DESKTOP WIDGETS
  // ─────────────────────────────────────────────

  Widget _buildDesktopTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: const BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9)))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          _locationPicker(),
          const SizedBox(width: 16),
          _iconContainer(Icons.notifications_none_outlined),
          const SizedBox(width: 16),
          _userAvatarSmall(),
        ],
      ),
    );
  }

  Widget _buildDesktopProfileCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFF1F5F9))),
      child: Row(
        children: [
          _userAvatarLarge(80),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Alexa Mathew', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
                    Icon(Icons.more_horiz, color: Color(0xFF94A3B8)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _desktopStat('Primary Service', 'Architect & Interior Designer'),
                    _vDivider(),
                    _desktopStat('Experience', '10 years / 50+ projects'),
                    _vDivider(),
                    _desktopStat('Location', 'Kochi / Kerala'),
                    _vDivider(),
                    _desktopStat('Rating', '4.8 / 5.0', icon: Icons.star),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopSearchAndFilter() {
    return Row(
      children: [
        Expanded(
          child: _searchBar('Search Projects...'),
        ),
        const SizedBox(width: 16),
        ElevatedButton.icon(
          onPressed: () => _showAddProjectDialog(context),
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Add Project'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0F172A),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            elevation: 0,
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────
  // MOBILE WIDGETS
  // ─────────────────────────────────────────────

  Widget _buildMobileTopBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 20, right: 20, top: 24, bottom: 12),
      color: Colors.transparent,
      child: Row(
        children: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu, color: Colors.black),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
          const Spacer(),
          _locationPicker(),
          const Spacer(),
          _iconContainer(Icons.notifications_none_outlined),
          const SizedBox(width: 12),
          _userAvatarSmall(),
        ],
      ),
    );
  }

  Widget _buildMobileProfileCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _userAvatarLarge(60),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Alexa Mathew', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
                    SizedBox(height: 4),
                    Text('Architect & Interior Designer', style: TextStyle(fontSize: 13, color: Color(0xFF64748B))),
                  ],
                ),
              ),
              const Icon(Icons.more_vert, color: Color(0xFFE2E8F0), size: 20),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 16),
          _mobileStatRow(Icons.anchor, 'Kochi / Kerala'),
          const SizedBox(height: 12),
          _mobileStatRow(Icons.folder_open_outlined, '10 yrs / 50+ projects'),
          const SizedBox(height: 12),
          _mobileStatRow(Icons.star, '4.8', iconColor: Color(0xFFFBBF24)),
        ],
      ),
    );
  }

  Widget _buildMobileSearchAndFilter() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _searchBar('Search here..')),
            const SizedBox(width: 12),
            Container(
              height: 44,
              width: 44,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFF1F5F9)),
              ),
              child: const Icon(Icons.tune, color: Color(0xFF64748B), size: 20),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: _categories.map((c) => _categoryChip(c)).toList()),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────
  // COMMON COMPONENTS
  // ─────────────────────────────────────────────

  Widget _buildTitleSection(bool isDesktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Portfolio', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
        const SizedBox(height: 4),
        Text('Showcase your architectural projects and expertise', style: TextStyle(fontSize: 14, color: Colors.grey[600])),
      ],
    );
  }

  Widget _locationPicker() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.location_on_outlined, size: 16, color: Color(0xFF421D5E)),
        const SizedBox(width: 6),
        const Text('Kochi, Kerala', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF421D5E))),
        const Icon(Icons.keyboard_arrow_down, size: 16, color: Color(0xFF421D5E)),
      ],
    );
  }

  Widget _iconContainer(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFF1F5F9))),
      child: Icon(icon, size: 18, color: const Color(0xFF64748B)),
    );
  }

  Widget _userAvatarSmall() {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(color: const Color(0xFF3B0B59), borderRadius: BorderRadius.circular(8)),
      alignment: Alignment.center,
      child: const Text('AM', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }

  Widget _userAvatarLarge(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: const Color(0xFF3B0B59), borderRadius: BorderRadius.circular(10)),
      alignment: Alignment.center,
      child: Text('AM', style: TextStyle(color: Colors.white, fontSize: size * 0.4, fontWeight: FontWeight.bold)),
    );
  }

  Widget _desktopStat(String label, String value, {IconData? icon}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8), fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Row(
          children: [
            if (icon != null) Icon(icon, size: 14, color: const Color(0xFFFBBF24)),
            if (icon != null) const SizedBox(width: 4),
            Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF475569))),
          ],
        ),
      ],
    );
  }

  Widget _mobileStatRow(IconData icon, String value, {Color? iconColor}) {
    return Row(
      children: [
        Icon(icon, size: 18, color: iconColor ?? const Color(0xFF94A3B8)),
        const SizedBox(width: 12),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF475569))),
      ],
    );
  }

  Widget _vDivider() {
    return Container(height: 30, width: 1, margin: const EdgeInsets.symmetric(horizontal: 24), color: const Color(0xFFF1F5F9));
  }

  Widget _searchBar(String hint) {
    return Container(
      height: 44,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFF1F5F9))),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          const Icon(Icons.search, size: 20, color: Color(0xFF94A3B8)),
          const SizedBox(width: 12),
          Expanded(child: TextField(decoration: InputDecoration(hintText: hint, hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13), border: InputBorder.none))),
        ],
      ),
    );
  }

  Widget _categoryChip(String label) {
    final isSelected = _selectedCategory == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedCategory = label),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF3E8FF) : Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: isSelected ? const Color(0xFFE2E8F0) : const Color(0xFFF1F5F9)),
        ),
        child: Text(label, style: TextStyle(color: isSelected ? const Color(0xFF0F172A) : const Color(0xFF64748B), fontSize: 13, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500)),
      ),
    );
  }

  Widget _buildProjectGrid(bool isDesktop, bool isTablet, List<PortfolioProject> projects) {
    int crossCount = isDesktop ? 3 : (isTablet ? 2 : 1);
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossCount,
        crossAxisSpacing: 24,
        mainAxisSpacing: 24,
        childAspectRatio: isDesktop ? 1.05 : 0.82,
      ),
      itemCount: projects.length,
      itemBuilder: (context, index) => _buildProjectCard(projects[index]),
    );
  }

  Widget _buildProjectCard(PortfolioProject project) {
    return GestureDetector(
      onTap: () => context.push('/portfolio-detail', extra: project),
      child: Container(
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFF1F5F9))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  child: Image.network(project.imageUrl, height: 160, width: double.infinity, fit: BoxFit.cover),
                ),
                if (project.isPremium)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(color: const Color(0xFF421D5E), borderRadius: BorderRadius.circular(6)),
                      child: const Center(child: Icon(Icons.workspace_premium_outlined, size: 18, color: Colors.white)),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(project.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF0F172A), fontFamily: 'Manrope')),
                  const SizedBox(height: 6),
                  Text(project.type, style: const TextStyle(fontSize: 14, color: Color(0xFF64748B), fontWeight: FontWeight.w400)),
                  const SizedBox(height: 16),
                  Wrap(children: project.tags.map((tag) => _tagItem(tag)).toList()),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, size: 16, color: Color(0xFF94A3B8)),
                          const SizedBox(width: 6),
                          Text(project.location, style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8))),
                        ],
                      ),
                      Row(
                        children: [
                          const Icon(Icons.calendar_today_outlined, size: 14, color: Color(0xFF94A3B8)),
                          const SizedBox(width: 6),
                          Text(project.completionYear.split(' ')[0], style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8))),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tagItem(String label) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: const Color(0xFFFAF5FF), borderRadius: BorderRadius.circular(6), border: Border.all(color: const Color(0xFFF3E8FF))),
      child: Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF581C87), fontWeight: FontWeight.w600)),
    );
  }
  void _showAddProjectDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black26, // Dimmest backdrop
      builder: (context) => Stack(
        children: [
          // Blur background
          Positioned.fill(
            child: BackdropFilter(
              filter: ColorFilter.mode(Colors.black.withOpacity(0.1), BlendMode.darken),
              child: const SizedBox.expand(),
            ),
          ),
          Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: const AddPortfolioProjectScreen(isDialog: true),
            ),
          ),
        ],
      ),
    );
  }
}
