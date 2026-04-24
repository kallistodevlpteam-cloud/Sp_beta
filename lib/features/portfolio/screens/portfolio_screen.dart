import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/project_provider.dart';
import '../../../core/models/project_model.dart';
import '../../home/widgets/role_drawer.dart';
import '../../../core/widgets/animated_action_button.dart';

class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({super.key});

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  String _selectedStatus = 'All';
  final List<String> _statuses = ['All', 'Planning', 'In Progress', 'Completed', 'On Hold'];
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 1024;
        final isTablet = constraints.maxWidth > 700;
        final authProvider = Provider.of<AuthProvider>(context);
        final role = authProvider.user?.role ?? 'INDIVIDUAL';
        final homeRoute = role == 'FIRM' ? '/firm-home' : '/individual-home';

        final projectProvider = context.watch<ProjectProvider>();
        final allProjects = projectProvider.projects;

        // Filter
        final projects = allProjects.where((p) {
          final matchStatus = _selectedStatus == 'All' ||
              p.status.toLowerCase() == _selectedStatus.toLowerCase();
          final matchSearch = _searchQuery.isEmpty ||
              p.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              p.location.toLowerCase().contains(_searchQuery.toLowerCase());
          return matchStatus && matchSearch;
        }).toList();

        return Scaffold(
          backgroundColor: const Color(0xFFFAFAFA),
          drawer: isDesktop ? null : RoleDrawer.of(context, activeItem: 'Portfolio'),
          floatingActionButton: !isDesktop
              ? AnimatedFAB(
                  onPressed: () => context.push('/create-project'),
                  backgroundColor: Colors.black,
                  icon: Icons.add,
                )
              : null,
          body: SafeArea(
            child: Row(
              children: [
                if (isDesktop)
                  RoleDrawer.sidebar(context, activeItem: 'Portfolio'),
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
                              _buildTitleSection(isDesktop, allProjects.length),
                              const SizedBox(height: 24),
                              if (isDesktop) _buildDesktopProfileCard(allProjects.length) else _buildMobileProfileCard(allProjects.length),
                              const SizedBox(height: 24),
                              if (isDesktop)
                                _buildDesktopSearchAndFilter()
                              else
                                _buildMobileSearchAndFilter(),
                              const SizedBox(height: 24),
                              _buildProjectGrid(isDesktop, isTablet, projects, projectProvider.isLoading),
                              const SizedBox(height: 80),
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
      decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9)))),
      child: const Row(mainAxisAlignment: MainAxisAlignment.end, children: [
        Icon(Icons.location_on_outlined, size: 16, color: Color(0xFF421D5E)),
        SizedBox(width: 6),
        Text('Kochi, Kerala',
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF421D5E))),
        SizedBox(width: 16),
      ]),
    );
  }

  Widget _buildDesktopProfileCard(int count) {
    final user = context.watch<AuthProvider>().user;
    final fullName = user?.fullName ?? 'Your Name';
    final role = user?.role ?? 'INDIVIDUAL';
    final displayRole = role
        .replaceAll('_', ' ')
        .toLowerCase()
        .replaceAllMapped(RegExp(r'(?:^|\s)\w'), (m) => m.group(0)!.toUpperCase());
    final avatar = user?.avatarUrl;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFF1F5F9))),
      child: Row(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: const Color(0xFFF1F5F9),
            backgroundImage: avatar != null ? NetworkImage(avatar) : null,
            child: avatar == null
                ? const Icon(Icons.person_rounded, size: 40, color: Color(0xFF64748B))
                : null,
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(fullName,
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0F172A))),
                    const Icon(Icons.more_horiz, color: Color(0xFF94A3B8)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _desktopStat('Role', displayRole),
                    _vDivider(),
                    _desktopStat('Total Projects', '$count'),
                    _vDivider(),
                    _desktopStat('Email', user?.email ?? '—'),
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
        Expanded(child: _searchBar('Search Projects...')),
        const SizedBox(width: 16),
        AnimatedActionButton(
          onPressed: () => context.push('/create-project'),
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Add Project'),
          backgroundColor: const Color(0xFF0F172A),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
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
          const Icon(Icons.location_on_outlined, size: 16, color: Color(0xFF421D5E)),
          const SizedBox(width: 4),
          const Text('Kochi, Kerala',
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF421D5E))),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _buildMobileProfileCard(int count) {
    final user = context.watch<AuthProvider>().user;
    final fullName = user?.fullName ?? 'Your Name';
    final role = user?.role ?? 'INDIVIDUAL';
    final displayRole = role
        .replaceAll('_', ' ')
        .toLowerCase()
        .replaceAllMapped(RegExp(r'(?:^|\s)\w'), (m) => m.group(0)!.toUpperCase());
    final avatar = user?.avatarUrl;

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
              CircleAvatar(
                radius: 30,
                backgroundColor: const Color(0xFFF1F5F9),
                backgroundImage: avatar != null ? NetworkImage(avatar) : null,
                child: avatar == null
                    ? const Icon(Icons.person_rounded, size: 30, color: Color(0xFF64748B))
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(fullName,
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0F172A))),
                    const SizedBox(height: 4),
                    Text(displayRole,
                        style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
                  ],
                ),
              ),
              const Icon(Icons.more_vert, color: Color(0xFFE2E8F0), size: 20),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 16),
          _mobileStatRow(Icons.email_outlined, user?.email ?? '—'),
          const SizedBox(height: 12),
          _mobileStatRow(Icons.folder_open_outlined, '$count Projects'),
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
            GestureDetector(
              onTap: () => context.push('/create-project'),
              child: Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: _statuses.map((s) => _statusChip(s)).toList()),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────
  // COMMON COMPONENTS
  // ─────────────────────────────────────────────

  Widget _buildTitleSection(bool isDesktop, int count) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Portfolio',
            style: TextStyle(
                fontSize: 24, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
        const SizedBox(height: 4),
        Text('$count projects showcased from your work',
            style: TextStyle(fontSize: 14, color: Colors.grey[600])),
      ],
    );
  }

  Widget _desktopStat(String label, String value, {IconData? icon}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 11, color: Color(0xFF94A3B8), fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Row(
          children: [
            if (icon != null) Icon(icon, size: 14, color: const Color(0xFFFBBF24)),
            if (icon != null) const SizedBox(width: 4),
            Text(value,
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF475569))),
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
        Text(value,
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF475569))),
      ],
    );
  }

  Widget _vDivider() {
    return Container(
        height: 30,
        width: 1,
        margin: const EdgeInsets.symmetric(horizontal: 24),
        color: const Color(0xFFF1F5F9));
  }

  Widget _searchBar(String hint) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFF1F5F9))),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          const Icon(Icons.search, size: 20, color: Color(0xFF94A3B8)),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                  border: InputBorder.none),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusChip(String label) {
    final isSelected = _selectedStatus == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedStatus = label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF3E8FF) : Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
              color: isSelected ? const Color(0xFFD8B4FE) : const Color(0xFFF1F5F9)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? const Color(0xFF581C87) : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // PROJECT GRID (uses real Project model)
  // ─────────────────────────────────────────────

  Widget _buildProjectGrid(
      bool isDesktop, bool isTablet, List<Project> projects, bool isLoading) {
    if (isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 60),
          child: CircularProgressIndicator(color: Color(0xFF421D5E)),
        ),
      );
    }

    if (projects.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 60),
          child: Column(
            children: [
              Icon(Icons.folder_open_outlined, size: 64, color: Colors.grey[300]),
              const SizedBox(height: 16),
              Text('No projects yet',
                  style: TextStyle(
                      fontSize: 16, color: Colors.grey[400], fontFamily: 'Manrope')),
              const SizedBox(height: 8),
              Text('Tap "Add Project" to start building your portfolio.',
                  style: TextStyle(
                      fontSize: 13, color: Colors.grey[300], fontFamily: 'Manrope')),
              const SizedBox(height: 24),
              AnimatedActionButton(
                onPressed: () => context.push('/create-project'),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add First Project'),
                backgroundColor: const Color(0xFF421D5E),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              ),
            ],
          ),
        ),
      );
    }

    final crossCount = isDesktop ? 3 : (isTablet ? 2 : 1);
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossCount,
        crossAxisSpacing: 24,
        mainAxisSpacing: 24,
        childAspectRatio: isDesktop ? 1.0 : 0.78,
      ),
      itemCount: projects.length,
      itemBuilder: (context, index) => AnimatedListItem(
        index: index,
        child: _buildProjectCard(projects[index]),
      ),
    );
  }

  Widget _buildProjectCard(Project project) {
    final statusColor = _statusColor(project.status);
    final hasImage = project.imageUrl != null && project.imageUrl!.isNotEmpty;

    return GestureDetector(
      onTap: () => context.push('/project-details/${project.id}'),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFF1F5F9)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Image / Placeholder ──
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: hasImage
                  ? Image.network(
                      project.imageUrl!,
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _imagePlaceholder(project),
                    )
                  : _imagePlaceholder(project),
            ),

            // ── Content ──
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        project.status.toUpperCase(),
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: statusColor,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      project.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                          fontFamily: 'Manrope'),
                    ),
                    const SizedBox(height: 6),
                    // Location
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 13, color: Color(0xFF94A3B8)),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            project.location.isNotEmpty ? project.location : 'No location',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    // Progress bar
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Progress',
                                style: TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF94A3B8),
                                    fontWeight: FontWeight.w600)),
                            Text('${(project.progress * 100).toStringAsFixed(0)}%',
                                style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF421D5E))),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: project.progress.clamp(0.0, 1.0),
                            backgroundColor: const Color(0xFFF1F5F9),
                            color: const Color(0xFF421D5E),
                            minHeight: 6,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Budget + Edit row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Budget',
                                style: TextStyle(
                                    fontSize: 10,
                                    color: Color(0xFF94A3B8),
                                    fontWeight: FontWeight.w600)),
                            Text(
                              '₹${_formatBudget(project.budget)}',
                              style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0F172A)),
                            ),
                          ],
                        ),
                        AnimatedActionButton(
                          onPressed: () =>
                              context.push('/edit-project/${project.id}', extra: project),
                          icon: const Icon(Icons.edit_outlined, size: 13),
                          label: const Text('Edit'),
                          backgroundColor: const Color(0xFFF8FAFC),
                          foregroundColor: const Color(0xFF64748B),
                          padding:
                              const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                          borderRadius: const BorderRadius.all(Radius.circular(8)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagePlaceholder(Project project) {
    return Container(
      height: 150,
      width: double.infinity,
      color: const Color(0xFFF8FAFC),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.apartment_outlined, size: 40, color: Color(0xFFCBD5E1)),
          const SizedBox(height: 8),
          Text(
            project.title,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                fontSize: 12, color: Color(0xFF94A3B8), fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return const Color(0xFF16A34A);
      case 'in progress':
      case 'inprogress':
        return const Color(0xFF2563EB);
      case 'on hold':
      case 'onhold':
        return const Color(0xFFD97706);
      default:
        return const Color(0xFF64748B);
    }
  }

  String _formatBudget(double budget) {
    if (budget >= 10000000) return '${(budget / 10000000).toStringAsFixed(1)}Cr';
    if (budget >= 100000) return '${(budget / 100000).toStringAsFixed(1)}L';
    if (budget >= 1000) return '${(budget / 1000).toStringAsFixed(0)}K';
    return budget.toStringAsFixed(0);
  }
}


