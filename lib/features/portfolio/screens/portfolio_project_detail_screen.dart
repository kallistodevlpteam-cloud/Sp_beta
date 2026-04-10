import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../models/portfolio_project_model.dart';
import '../providers/portfolio_provider.dart';
import '../../home/widgets/app_drawer.dart';

class PortfolioProjectDetailScreen extends StatelessWidget {
  final PortfolioProject project;

  const PortfolioProjectDetailScreen({
    super.key,
    required this.project,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 1024;
        final authProvider = Provider.of<AuthProvider>(context);
        final role = authProvider.user?.role ?? 'INDIVIDUAL';
        final homeRoute = role == 'FIRM' ? '/firm-home' : '/individual-home';

        return Scaffold(
          backgroundColor: const Color(0xFFFAFAFA),
          drawer: isDesktop ? null : AppDrawer(activeItem: 'Portfolio', homeRoute: homeRoute),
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
                          padding: EdgeInsets.symmetric(
                            horizontal: isDesktop ? 60 : 20,
                            vertical: 30,
                          ),
                          child: Center(
                            child: Container(
                              constraints: BoxConstraints(
                                maxWidth: isDesktop ? 1100 : double.infinity,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildProjectHeader(context, isDesktop),
                                  const SizedBox(height: 32),
                                  _buildImageSlider(isDesktop),
                                  const SizedBox(height: 40),
                                  _buildProjectOverviewCard(isDesktop),
                                  const SizedBox(height: 48),
                                  _buildSeeAllProjects(context, isDesktop),
                                  const SizedBox(height: 60),
                                ],
                              ),
                            ),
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

  Widget _buildDesktopTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          _locationPicker(),
          const SizedBox(width: 16),
          _iconContainer(Icons.notifications_none_outlined),
          const SizedBox(width: 16),
          _userAvatarSmall(),
          const Icon(Icons.keyboard_arrow_down, size: 16, color: Color(0xFF94A3B8)),
        ],
      ),
    );
  }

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

  Widget _buildProjectHeader(BuildContext context, bool isDesktop) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 18, color: Color(0xFF0F172A)),
          onPressed: () => Navigator.of(context).pop(),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
        const SizedBox(width: 24),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                project.title,
                style: TextStyle(
                  fontSize: isDesktop ? 32 : 24,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.location_on_outlined, size: 16, color: Color(0xFF94A3B8)),
                  const SizedBox(width: 6),
                  Text(
                    project.location,
                    style: const TextStyle(fontSize: 15, color: Color(0xFF94A3B8)),
                  ),
                ],
              ),
            ],
          ),
        ),
        Container(
          height: 40,
          width: 40,
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFF1F5F9)),
          ),
          child: IconButton(
            onPressed: () {},
            icon: const Icon(Icons.more_vert, color: Color(0xFF94A3B8), size: 20),
          ),
        ),
      ],
    );
  }

  Widget _buildImageSlider(bool isDesktop) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.network(
            project.imageUrl,
            height: isDesktop ? 450 : 260,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
        Positioned(
          right: 24,
          top: 0,
          bottom: 0,
          child: Center(
            child: Container(
              height: 48,
              width: 48,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))],
              ),
              child: const Icon(Icons.chevron_right, size: 24, color: Color(0xFF0F172A)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProjectOverviewCard(bool isDesktop) {
    return Container(
      padding: EdgeInsets.all(isDesktop ? 40 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          if (isDesktop) const BoxShadow(color: Color(0x05000000), blurRadius: 20, offset: Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Project Overview',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            project.description,
            style: const TextStyle(
              fontSize: 15,
              color: Color(0xFF64748B),
              height: 1.6,
            ),
          ),
          const SizedBox(height: 40),
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      _infoRow(Icons.location_on_outlined, 'Location :', project.location),
                      const SizedBox(height: 20),
                      _infoRow(Icons.person_outline, 'Client :', project.client),
                    ],
                  ),
                ),
                const SizedBox(width: 80),
                Expanded(
                  child: Column(
                    children: [
                      _infoRow(Icons.account_balance_wallet_outlined, 'Total Budget :', project.budget),
                      const SizedBox(height: 20),
                      _infoRow(Icons.folder_open_outlined, 'Project Type :', project.type),
                    ],
                  ),
                ),
              ],
            )
          else
            Column(
              children: [
                _infoRow(Icons.location_on_outlined, 'Location :', project.location),
                const SizedBox(height: 16),
                _infoRow(Icons.person_outline, 'Client :', project.client),
                const SizedBox(height: 16),
                _infoRow(Icons.account_balance_wallet_outlined, 'Total Budget :', project.budget),
                const SizedBox(height: 16),
                _infoRow(Icons.folder_open_outlined, 'Project Type :', project.type),
                const SizedBox(height: 16),
                _infoRow(Icons.calendar_today_outlined, 'Completion :', project.completionYear),
              ],
            ),
          if (isDesktop) ...[
            const SizedBox(height: 20),
            _infoRow(Icons.calendar_today_outlined, 'Completion :', project.completionYear),
          ]
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: const Color(0xFF94A3B8)),
        const SizedBox(width: 14),
        Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Color(0xFF64748B),
          ),
        ),
        const Spacer(),
        Text(
            value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E293B),
          ),
        ),
      ],
    );
  }

  Widget _buildSeeAllProjects(BuildContext context, bool isDesktop) {
    final portfolioProvider = Provider.of<PortfolioProvider>(context);
    final allProjects = portfolioProvider.projects;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'See All Projects',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 32),
        if (isDesktop)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 30,
              mainAxisSpacing: 30,
              childAspectRatio: 0.8,
            ),
            itemCount: allProjects.length > 3 ? 3 : allProjects.length,
            itemBuilder: (context, index) => _buildProjectCard(context, allProjects[index]),
          )
        else
          SizedBox(
            height: 480, // Increased height for mobile
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: allProjects.length,
              itemBuilder: (context, index) {
                final otherProject = allProjects[index];
                return Container(
                  width: 320,
                  margin: const EdgeInsets.only(right: 20),
                  child: _buildProjectCard(context, otherProject),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildProjectCard(BuildContext context, PortfolioProject project) {
    return GestureDetector(
      onTap: () => context.push('/portfolio-detail', extra: project),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF1F5F9)),
          boxShadow: const [BoxShadow(color: Color(0x05000000), blurRadius: 15, offset: Offset(0, 5))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  child: Image.network(
                    project.imageUrl,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                if (project.isPremium)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: const Color(0xFF421D5E),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Center(
                        child: Icon(Icons.workspace_premium_outlined, size: 20, color: Colors.white),
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    project.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                      fontFamily: 'Manrope',
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    project.type,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: project.tags.map((tag) => _tagItem(tag)).toList(),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(Icons.location_on_outlined, size: 16, color: Color(0xFF94A3B8)),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                project.location,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.calendar_today_outlined, size: 15, color: Color(0xFF94A3B8)),
                          const SizedBox(width: 6),
                          Text(
                            project.completionYear.split(' ')[0],
                            style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                          ),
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF5FF),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFF3E8FF)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          color: Color(0xFF581C87),
          fontWeight: FontWeight.w600,
        ),
      ),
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
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Icon(icon, size: 18, color: const Color(0xFF64748B)),
    );
  }

  Widget _userAvatarSmall() {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: const Color(0xFF3B0B59),
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: const Text(
        'AM',
        style: TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
