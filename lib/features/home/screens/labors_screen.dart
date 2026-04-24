import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../home/widgets/role_drawer.dart';
import '../../../core/widgets/app_top_bar.dart';
import 'add_labor_screen.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/labor_provider.dart';
import '../../../core/widgets/animated_action_button.dart';

class Labor {
  final String id;
  final String name;
  final String phone;
  final String location;
  final String altPhone;
  final String radius;
  final List<String> skills;
  final String rate;
  final String joinedYear;
  final String imageUrl;
  final bool isActive;

  Labor({
    required this.id,
    required this.name,
    required this.phone,
    required this.location,
    required this.altPhone,
    required this.radius,
    required this.skills,
    required this.rate,
    required this.joinedYear,
    required this.imageUrl,
    this.isActive = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'location': location,
      'altPhone': altPhone,
      'radius': radius,
      'skills': skills,
      'rate': rate,
      'joinedYear': joinedYear,
      'imageUrl': imageUrl,
      'isActive': isActive,
    };
  }
}

class LaborsScreen extends StatefulWidget {
  const LaborsScreen({super.key});

  @override
  State<LaborsScreen> createState() => _LaborsScreenState();
}

class _LaborsScreenState extends State<LaborsScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String _activeFilter = 'All';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    // Ensure labor stream is active
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LaborProvider>().startListening();
    });
  }

  List<Labor> _filteredLabors(List<Labor> all) {
    var filtered = all;
    if (_activeFilter == 'Active') {
      filtered = filtered.where((l) => l.isActive).toList();
    } else if (_activeFilter == 'Inactive') {
      filtered = filtered.where((l) => !l.isActive).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      filtered = filtered.where((l) =>
          l.name.toLowerCase().contains(q) ||
          l.phone.contains(q) ||
          l.location.toLowerCase().contains(q) ||
          l.skills.any((s) => s.toLowerCase().contains(q))).toList();
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final laborProvider = Provider.of<LaborProvider>(context);
    final labors = _filteredLabors(laborProvider.labors);

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = constraints.maxWidth > 1024;
        final bool isTablet = constraints.maxWidth > 700 && constraints.maxWidth <= 1024;

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: Colors.white,
          drawer: (isDesktop || isTablet) ? null : RoleDrawer.of(context, activeItem: 'Labors'),
          body: Row(
            children: [
              if (isDesktop || isTablet)
                RoleDrawer.sidebar(context, activeItem: 'Labors'),
              Expanded(
                child: SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppTopBar(
                        location: 'Kochi, Kerala',
                        isDesktop: isDesktop || isTablet,
                      ),
                      Expanded(
                        child: laborProvider.isLoading
                            ? _buildLoadingState()
                            : laborProvider.error != null
                                ? _buildErrorState(laborProvider.error!)
                                : SingleChildScrollView(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: (isDesktop || isTablet) ? 40 : 24,
                                      vertical: (isDesktop || isTablet) ? 20 : 0,
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        _buildHeader(laborProvider.labors.length),
                                        const SizedBox(height: 24),
                                        _buildActionBar(isDesktop || isTablet),
                                        const SizedBox(height: 24),
                                        if (isDesktop)
                                          _buildDesktopTable(context, labors)
                                        else if (isTablet)
                                          _buildTabletGrid(context, labors)
                                        else
                                          _buildMobileList(context, labors),
                                        const SizedBox(height: 40),
                                      ],
                                    ),
                                  ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          floatingActionButton: (isDesktop || isTablet)
              ? null
              : AnimatedFAB(
                  onPressed: () => AddLaborDialog.show(context, false),
                  backgroundColor: const Color(0xFF0C0C0C),
                  icon: Icons.add,
                ),
        );
      },
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 800),
        builder: (context, value, _) => Opacity(
          opacity: value,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 48, height: 48,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: const Color(0xFF421D5E),
                  backgroundColor: const Color(0xFFF3E8FF),
                ),
              ),
              const SizedBox(height: 20),
              const Text('Loading workforce...', style: TextStyle(fontSize: 14, color: Color(0xFF94A3B8), fontFamily: 'Manrope')),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 56, color: Color(0xFFCBD5E1)),
            const SizedBox(height: 16),
            const Text('Connection Error', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF1E293B))),
            const SizedBox(height: 8),
            Text(error, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8))),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => context.read<LaborProvider>().startListening(),
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1B1C1E),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }


  void _showDeleteConfirmation(BuildContext context, Labor labor) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.red[50], shape: BoxShape.circle),
              child: Icon(Icons.warning_amber_rounded, color: Colors.red[400], size: 24),
            ),
            const SizedBox(width: 12),
            const Text('Delete Labor', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
          ],
        ),
        content: Text(
          'Are you sure you want to delete ${labor.name}? This action cannot be undone.',
          style: const TextStyle(color: Color(0xFF64748B), fontSize: 14),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        actions: [
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF1F5F9),
                    foregroundColor: const Color(0xFF475569),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AnimatedDeleteButton(
                  label: 'Delete',
                  onPressed: () async {
                    Navigator.pop(context);
                    final provider = context.read<LaborProvider>();
                    await provider.deleteLabor(labor.id);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(int totalCount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Labors',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Colors.black,
              ),
            ),
            const SizedBox(width: 12),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 600),
              builder: (_, v, child) => Opacity(opacity: v, child: child),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3E8FF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$totalCount',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF421D5E), fontFamily: 'Manrope'),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Manage and organize your workforce efficiently',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: Color(0xFF717182),
          ),
        ),
      ],
    );
  }

  Widget _buildActionBar(bool isWide) {
    if (isWide) {
      return Row(
        children: [
          Expanded(flex: 3, child: _buildSearchBar()),
          const SizedBox(width: 12),
          _buildFilterIcon(),
          const SizedBox(width: 24),
          _buildFilterChips(),
          const Spacer(),
          _buildAddButton(),
        ],
      );
    }
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _buildSearchBar()),
            const SizedBox(width: 12),
            _buildFilterIcon(),
          ],
        ),
        const SizedBox(height: 16),
        _buildFilterChips(),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: TextField(
        onChanged: (v) => setState(() => _searchQuery = v),
        decoration: const InputDecoration(
          hintText: 'Search Labors...',
          hintStyle: TextStyle(color: Color(0xFFAAAAAA), fontSize: 13),
          prefixIcon: Icon(Icons.search, color: Color(0xFFAAAAAA), size: 20),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  Widget _buildFilterIcon() {
    return Container(
      height: 48,
      width: 48,
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFEEEEEE)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(Icons.tune_rounded, color: Color(0xFF717182)),
    );
  }

  Widget _buildFilterChips() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _filterChip('All', _activeFilter == 'All'),
          _filterChip('Active', _activeFilter == 'Active'),
          _filterChip('Inactive', _activeFilter == 'Inactive'),
        ],
      ),
    );
  }

  Widget _filterChip(String label, bool isActive) {
    return GestureDetector(
      onTap: () => setState(() => _activeFilter = label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          boxShadow: isActive ? [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2)),
            BoxShadow(color: const Color(0xFF421D5E).withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 2)),
          ] : null,
        ),
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 250),
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isActive ? const Color(0xFF421D5E) : const Color(0xFF717182),
          ),
          child: Text(label),
        ),
      ),
    );
  }

  Widget _buildAddButton() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = MediaQuery.of(context).size.width > 1024;
        return AnimatedActionButton(
          onPressed: () => AddLaborDialog.show(context, isDesktop),
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Add Labor'),
          backgroundColor: const Color(0xFF1B1C1E),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        );
      }
    );
  }

  Widget _buildMobileList(BuildContext context, List<Labor> labors) {
    if (labors.isEmpty) {
      return _buildEmptyState(context);
    }
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: labors.length,
      itemBuilder: (context, index) => AnimatedListItem(
        index: index,
        child: _LaborCard(
          labor: labors[index],
          onDelete: () => _showDeleteConfirmation(context, labors[index]),
        ),
      ),
    );
  }

  Widget _buildTabletGrid(BuildContext context, List<Labor> labors) {
    if (labors.isEmpty) {
      return _buildEmptyState(context);
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
        mainAxisExtent: 320,
      ),
      itemCount: labors.length,
      itemBuilder: (context, index) => AnimatedListItem(
        index: index,
        child: _LaborCard(
          labor: labors[index],
          onDelete: () => _showDeleteConfirmation(context, labors[index]),
        ),
      ),
    );
  }

  Widget _buildDesktopTable(BuildContext context, List<Labor> labors) {
    if (labors.isEmpty) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFEEEEEE)),
        ),
        child: _buildEmptyState(context),
      );
    }
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 1000),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                color: const Color(0xFFFCFCFD),
                child: Row(
                  children: [
                    _headerText('SL.NO.', 60),
                    _headerText('NAME', 200),
                    _headerText('WORKING SINCE', 150),
                    _headerText('WAGE', 120),
                    _headerText('LOCATION', 180),
                    _headerText('SERVICE RADIUS', 150),
                    _headerText('SERVICES', 150),
                    _headerText('ACTIONS', 100),
                  ],
                ),
              ),
              ...labors.asMap().entries.map((entry) {
                final i = entry.key;
                final labor = entry.value;
                return MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () => context.push('/labor-detail', extra: labor.toMap()),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                      decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFFEEEEEE)))),
                      child: Row(
                        children: [
                          _cellText('${i + 1}', 60),
                          SizedBox(
                            width: 200,
                            child: Row(
                              children: [
                                _avatarIcon(32),
                                const SizedBox(width: 12),
                                Expanded(child: _nameAndPhone(labor)),
                              ],
                            ),
                          ),
                          _cellText(labor.joinedYear, 150),
                          _cellText(labor.rate, 120),
                          _cellText(labor.location, 180),
                          _cellText(labor.radius, 150),
                          SizedBox(width: 150, child: _skillsList(labor.skills)),
                          _actionIcons(context, labor),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _headerText(String label, double width) {
    return SizedBox(width: width, child: Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)));
  }

  Widget _cellText(String text, double width) {
    return SizedBox(width: width, child: Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)));
  }

  Widget _avatarIcon(double size) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(color: const Color(0xFFF3E8FF), borderRadius: BorderRadius.circular(size * 0.2)),
      child: Center(child: Icon(Icons.person, size: size * 0.6, color: const Color(0xFF421D5E))),
    );
  }

  Widget _nameAndPhone(Labor labor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(labor.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
        Text(labor.phone, style: const TextStyle(color: Color(0xFF717182), fontSize: 11)),
      ],
    );
  }

  Widget _skillsList(List<String> skills) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...skills.take(2).map((s) => _skillTag(s)),
        if (skills.length > 2) const Text('+1 more', style: TextStyle(fontSize: 10, color: Color(0xFF717182))),
      ],
    );
  }

  Widget _skillTag(String skill) {
    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: const Color(0xFFFBF4FF), borderRadius: BorderRadius.circular(4)),
      child: Text(skill, style: const TextStyle(fontSize: 10, color: Color(0xFF421D5E), fontWeight: FontWeight.w600)),
    );
  }

  Widget _actionIcons(BuildContext context, Labor labor) {
    return SizedBox(
      width: 100,
      child: Row(
        children: [
          AnimatedIconAction(
            icon: Icons.visibility_outlined,
            onTap: () => context.push('/labor-detail', extra: labor.toMap()),
            color: Colors.grey[400]!,
            tooltip: 'View',
          ),
          AnimatedIconAction(
            icon: Icons.edit_outlined,
            onTap: () => AddLaborDialog.show(context, true, labor: labor),
            color: Colors.grey[400]!,
            tooltip: 'Edit',
          ),
          AnimatedIconAction(
            icon: Icons.delete_outline,
            onTap: () => _showDeleteConfirmation(context, labor),
            color: Colors.red[300]!,
            hoverBackgroundColor: Colors.red[50],
            tooltip: 'Delete',
          ),
        ],
      ),
    );
  }
  Widget _buildEmptyState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 64),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Color(0xFFF3E8FF),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.groups_outlined, size: 48, color: Color(0xFF421D5E)),
            ),
            const SizedBox(height: 20),
            const Text(
              'No labors added yet',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF1E293B)),
            ),
            const SizedBox(height: 8),
            const Text(
              'Add your first team member to get started.',
              style: TextStyle(fontSize: 14, color: Color(0xFF94A3B8)),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => AddLaborDialog.show(context, MediaQuery.of(context).size.width > 600),
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add Labour'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1B1C1E),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
class _LaborCard extends StatelessWidget {
  final Labor labor;
  final VoidCallback onDelete;
  const _LaborCard({required this.labor, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/labor-detail', extra: labor.toMap()),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFEEEEEE)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  height: 56,
                  width: 56,
                  decoration: BoxDecoration(color: const Color(0xFFF3E8FF), borderRadius: BorderRadius.circular(8)),
                  child: const Center(child: Icon(Icons.person, size: 28, color: Color(0xFF421D5E))),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(child: Text(labor.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15), overflow: TextOverflow.ellipsis)),
                          const SizedBox(width: 4),
                          Text('(#${labor.id})', style: const TextStyle(fontSize: 12, color: Color(0xFF717182))),
                          const Spacer(),
                          Builder(
                            builder: (context) => AnimatedIconAction(
                              icon: Icons.edit_outlined,
                              onTap: () {
                                final isWide = MediaQuery.of(context).size.width > 600;
                                AddLaborDialog.show(context, isWide, labor: labor);
                              },
                              color: Colors.grey[400]!,
                              tooltip: 'Edit',
                            ),
                          ),
                          AnimatedIconAction(
                            icon: Icons.delete_outline,
                            onTap: onDelete,
                            color: Colors.red[300]!,
                            hoverBackgroundColor: Colors.red[50],
                            tooltip: 'Delete',
                          ),
                        ],
                      ),
                      Text(labor.phone, style: const TextStyle(color: Color(0xFF717182), fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _infoRow(Icons.location_on_outlined, labor.location),
            const SizedBox(height: 8),
            _infoRow(Icons.phone_outlined, labor.altPhone),
            const SizedBox(height: 8),
            _infoRow(Icons.anchor_rounded, labor.radius),
            const SizedBox(height: 16),
            Row(
              children: labor.skills.take(3).map((s) => _skillTag(s)).toList(),
            ),
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _bottomStat(Icons.timer_outlined, labor.rate),
                _bottomStat(Icons.calendar_today_outlined, 'Since ${labor.joinedYear}'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF717182), size: 16),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 13, color: Color(0xFF1A1A1A)))),
      ],
    );
  }

  Widget _skillTag(String skill) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(color: const Color(0xFFFBF4FF), borderRadius: BorderRadius.circular(4)),
      child: Text(skill, style: const TextStyle(fontSize: 11, color: Color(0xFF421D5E), fontWeight: FontWeight.w600)),
    );
  }

  Widget _bottomStat(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF717182), size: 16),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
