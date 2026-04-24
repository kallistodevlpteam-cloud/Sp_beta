import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../home/widgets/role_drawer.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/models/project_model.dart';
import '../widgets/edit_project_dialog.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/project_provider.dart';

class ProjectDetailsScreen extends StatefulWidget {
  final Project? project;
  const ProjectDetailsScreen({super.key, this.project});

  @override
  State<ProjectDetailsScreen> createState() => _ProjectDetailsScreenState();
}

class _ProjectDetailsScreenState extends State<ProjectDetailsScreen> {
  String activeTab = 'Tasks';

  Project get _p => widget.project ?? Project(
    id: 'demo', title: 'Skyline Apartments',
    description: 'A residential apartment project in Trivandrum featuring modern architecture, efficient floor planning, and high-quality construction.',
    budget: 5000000, status: 'in progress', location: 'Trivandrum, Kerala',
    progress: 0.65, ownerId: '', createdAt: DateTime.now(), updatedAt: DateTime.now(),
  );

  @override
  Widget build(BuildContext context) {
    bool isWideScreen = MediaQuery.of(context).size.width > 900;
    
    // Attempt to get the real-time updated project from provider
    final pp = context.watch<ProjectProvider>();
    final targetId = widget.project?.id;
    Project project = _p;
    if (targetId != null) {
      try {
        project = pp.projects.firstWhere((p) => p.id == targetId);
      } catch (_) {}
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      drawer: isWideScreen ? null : RoleDrawer.of(context, activeItem: 'Projects'),
      body: SafeArea(
        child: Row(
          children: [
            if (isWideScreen)
              RoleDrawer.sidebar(context, activeItem: 'Projects'),
            Expanded(
              child: Column(
                children: [
                  const AppTopBar(location: 'Kochi, Kerala'),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Center(
                        child: Container(
                          constraints: BoxConstraints(maxWidth: isWideScreen ? 1000 : double.infinity),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                child: Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                                      onPressed: () => context.pop(),
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            project.title,
                                            style: const TextStyle(
                                              fontSize: 22, fontWeight: FontWeight.w800,
                                              fontFamily: 'Manrope', color: Colors.black,
                                            ),
                                          ),
                                          Row(
                                            children: [
                                              const Icon(Icons.location_on, size: 14, color: Color(0xFF64748B)),
                                              const SizedBox(width: 4),
                                              Text(
                                                project.location.isNotEmpty ? project.location : 'No location set',
                                                style: TextStyle(fontSize: 13, color: Colors.grey[600], fontFamily: 'Manrope'),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Spacer(),
                                    Container(
                                      margin: const EdgeInsets.only(right: 10),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(color: const Color(0xFFF1F5F9)),
                                      ),
                                      child: PopupMenuButton<String>(
                                        icon: const Icon(Icons.more_vert_rounded, color: Color(0xFF64748B)),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                        position: PopupMenuPosition.under,
                                        onSelected: (value) {
                                          if (value == 'edit') {
                                            if (isWideScreen) {
                                              showDialog(
                                                context: context,
                                                builder: (context) => EditProjectDialog(project: project),
                                              );
                                            } else {
                                              context.push('/edit-project/${project.id}', extra: project);
                                            }
                                          } else if (value == 'delete') {
                                            showDialog(
                                              context: context,
                                              builder: (ctx) => AlertDialog(
                                                title: const Text('Delete Project', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.bold)),
                                                content: const Text('Are you sure you want to delete this project? This action cannot be undone.', style: TextStyle(fontFamily: 'Manrope')),
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () => Navigator.pop(ctx),
                                                    child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                                                  ),
                                                  TextButton(
                                                    onPressed: () async {
                                                      Navigator.pop(ctx);
                                                      // Assuming project provider has a delete method:
                                                      try {
                                                        await context.read<ProjectProvider>().deleteProject(project.id);
                                                        if (context.mounted) {
                                                          context.pop();
                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                            const SnackBar(content: Text('Project deleted successfully')),
                                                          );
                                                        }
                                                      } catch (e) {
                                                        if (context.mounted) {
                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                            SnackBar(content: Text('Error: $e')),
                                                          );
                                                        }
                                                      }
                                                    },
                                                    child: const Text('Delete', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                                                  ),
                                                ],
                                              ),
                                            );
                                          }
                                        },
                                        itemBuilder: (context) => [
                                          const PopupMenuItem(
                                            value: 'edit',
                                            child: Row(
                                              children: [
                                                Icon(Icons.edit_outlined, size: 18, color: Color(0xFF64748B)),
                                                SizedBox(width: 8),
                                                Text('Edit Project', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w600)),
                                              ],
                                            ),
                                          ),
                                          const PopupMenuItem(
                                            value: 'delete',
                                            child: Row(
                                              children: [
                                                Icon(Icons.delete_outline_rounded, size: 18, color: Colors.red),
                                                SizedBox(width: 8),
                                                Text('Delete Project', style: TextStyle(color: Colors.red, fontFamily: 'Manrope', fontWeight: FontWeight.w600)),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Image / cover
                              _buildImageSlider(project),

                              // Project Overview
                              _buildOverviewCard(project),

                              // Progress
                              _buildProgressCard(project),

                              // Tabs
                              _buildTabs(),

                              // Tabs Content (Active Tab)
                              if (activeTab == 'Tasks') _buildTasksList(),
                              if (activeTab == 'Milestones') _buildMilestonesList(),
                              if (activeTab == 'Files') _buildFilesList(),
                              if (activeTab == 'Payments') _buildPaymentsContent(project),

                              // Quick Stats
                              _buildQuickStats(),

                              // Activity Log
                              _buildActivityLog(),

                              const SizedBox(height: 40),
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
  }

  Widget _buildImageSlider(Project project) {
    final hasImage = project.imageUrl != null && project.imageUrl!.isNotEmpty;
    return Container(
      height: 200,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: hasImage
            ? Image.network(project.imageUrl!, width: double.infinity, height: 200, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _noImagePlaceholder(project))
            : _noImagePlaceholder(project),
      ),
    );
  }

  Widget _noImagePlaceholder(Project project) {
    return Container(
      width: double.infinity, height: 200,
      color: const Color(0xFFF8FAFC),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.apartment_outlined, size: 48, color: Color(0xFFCBD5E1)),
          const SizedBox(height: 8),
          Text(project.title, style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8), fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildOverviewCard(Project project) {
    final budgetStr = project.budget >= 100000
        ? '₹${(project.budget / 100000).toStringAsFixed(1)}L'
        : '₹${project.budget.toStringAsFixed(0)}';
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Project Overview',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, fontFamily: 'Manrope')),
          const SizedBox(height: 12),
          Text(
            project.description.isNotEmpty ? project.description : 'No description provided.',
            style: TextStyle(fontSize: 14, color: Colors.grey[600], height: 1.5, fontFamily: 'Manrope'),
          ),
          const SizedBox(height: 16),
          Row(children: [
            _tag(project.status.toUpperCase()),
          ]),
          const Divider(height: 32, thickness: 1, color: Color(0xFFF1F5F9)),
          Row(
            children: [
              Expanded(child: _infoItem(Icons.account_balance_wallet_outlined, 'Budget :', budgetStr)),
              Expanded(child: _infoItem(Icons.update_outlined, 'Status :', project.status.replaceAll('_', ' ').toUpperCase())),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFDF4FF),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF80129B),
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _infoItem(IconData icon, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: Colors.grey[600]),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
          ],
        ),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
      ],
    );
  }

  Widget _buildProgressCard(Project project) {
    final pct = project.progress.clamp(0.0, 1.0);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Progress',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, fontFamily: 'Manrope')),
          const SizedBox(height: 20),
          _progressBar('Overall', pct, '${(pct * 100).toStringAsFixed(0)}%', const Color(0xFF3A0148)),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          _tabItem('Tasks'),
          _tabItem('Milestones'),
          _tabItem('Files'),
          _tabItem('Payments'),
        ],
      ),
    );
  }

  Widget _buildMilestonesList() {
    return Container(
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Milestones', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                Row(
                  children: const [
                    Icon(Icons.add, size: 20, color: Color(0xFF80129B)),
                    SizedBox(width: 4),
                    Text('Milestone', style: TextStyle(color: Color(0xFF80129B), fontWeight: FontWeight.w700)),
                  ],
                ),
              ],
            ),
          ),
          _milestoneItem('BOQ & Cost Estimation Finalization', '12 Feb 2026', false),
          _milestoneItem('Architectural Design Approval', '12 Feb 2026', false),
          _milestoneItem('Structural Design', '12 Feb 2026', true),
          _milestoneItem('Project Planning', '12 Feb 2026', true),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _milestoneItem(String title, String dueDate, bool isCompleted) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 25),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 4),
                child: Icon(
                  isCompleted ? Icons.check_circle : Icons.watch_later_outlined,
                  size: 20,
                  color: isCompleted ? const Color(0xFF10B981) : const Color(0xFF94A3B8),
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: const Color(0xFFF1F5F9),
              ),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 6),
                Text('Due Date : $dueDate', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilesList() {
    return Container(
      margin: const EdgeInsets.all(20),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Files', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                Row(
                  children: const [
                    Icon(Icons.add, size: 20, color: Color(0xFF80129B)),
                    SizedBox(width: 4),
                    Text('File', style: TextStyle(color: Color(0xFF80129B), fontWeight: FontWeight.w700)),
                  ],
                ),
              ],
            ),
          ),
          _fileCard('Site_Analysis_Report.pdf', 'Andra (#I001)', 'Feb 10, 2026 · 10:00 AM', Colors.red, Icons.picture_as_pdf),
          const SizedBox(height: 15),
          _fileCard('Skyline_3D_Elevation.jpg', 'Andra (#I001)', 'Feb 10, 2026 · 10:00 AM', Colors.blue, Icons.image),
        ],
      ),
    );
  }

  Widget _fileCard(String fileName, String uploader, String date, Color iconColor, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        children: [
          Container(
            height: 100,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFFFAFAFA),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Center(
              child: Icon(icon, size: 36, color: iconColor),
            ),
          ),
          Container(
            height: 1,
            color: const Color(0xFFF1F5F9),
          ),
          Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.file_download_outlined, color: Color(0xFF64748B), size: 20),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(fileName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                      const SizedBox(height: 4),
                      Text('Uploaded by  $uploader', style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
                      Text(date, style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentsContent(Project project) {
    final budgetStr = project.budget >= 100000
        ? '₹${(project.budget / 100000).toStringAsFixed(1)}L'
        : '₹${project.budget.toStringAsFixed(0)}';
    final pct = project.progress.clamp(0.0, 1.0);
    return Container(
      margin: const EdgeInsets.all(20),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Payments', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                Row(
                  children: const [
                    Icon(Icons.add, size: 20, color: Color(0xFF80129B)),
                    SizedBox(width: 4),
                    Text('Payment', style: TextStyle(color: Color(0xFF80129B), fontWeight: FontWeight.w700)),
                  ],
                ),
              ],
            ),
          ),
          // Payment Summary Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFFDF4FF),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFF5D0FE)),
            ),
            child: Column(
              children: [
                const Text('₹50,00,000', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Color(0xFF1E293B))),
                const SizedBox(height: 4),
                const Text('Total Project Value', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                const SizedBox(height: 20),
                _progressBar('', 0.65, '65%', const Color(0xFF3A0148)),
                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    RichText(
                      text: const TextSpan(
                        style: TextStyle(fontSize: 12, color: Color(0xFF64748B), fontFamily: 'Manrope'),
                        children: [
                          TextSpan(text: 'Paid: '),
                          TextSpan(text: '₹30,00,000', style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF475569))),
                        ],
                      ),
                    ),
                    RichText(
                      text: const TextSpan(
                        style: TextStyle(fontSize: 12, color: Color(0xFF64748B), fontFamily: 'Manrope'),
                        children: [
                          TextSpan(text: 'Pending: '),
                          TextSpan(text: '₹20,00,000', style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF475569))),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _paymentItem('Foundation Work', 'Milestone 1', '₹15,00,000', 'Released', const Color(0xFFDCFCE7), const Color(0xFF166534)),
          _paymentItem('Structural Drawings', 'Milestone 2', '₹20,00,000', 'Pending', const Color(0xFFFFF7ED), const Color(0xFF9A3412)),
          _paymentItem('Interior Work', 'Milestone 3', '₹20,00,000', 'Pending', const Color(0xFFFFF7ED), const Color(0xFF9A3412)),
        ],
      ),
    );
  }

  Widget _paymentItem(String title, String milestone, String amount, String status, Color bgColor, Color textColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
              const SizedBox(height: 4),
              Text(milestone, style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(amount, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  status,
                  style: TextStyle(color: textColor, fontSize: 10, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  _progressBar(String label, double progress, String percent, Color color) {
    return Column(
      children: [
        if (label.isNotEmpty)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF64748B))),
              Text(percent, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: color)),
            ],
          ),
        if (label.isNotEmpty) const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: color.withOpacity(0.1),
            color: color,
            minHeight: 4,
          ),
        ),
      ],
    );
  }

  Widget _tabItem(String label) {
    bool isSelected = activeTab == label;
    return GestureDetector(
      onTap: () => setState(() => activeTab = label),
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: isSelected ? Border.all(color: const Color(0xFFF1F5F9)) : null,
          boxShadow: isSelected ? [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: const Offset(0, 2))] : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.black : const Color(0xFF64748B),
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildTasksList() {
    return Container(
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Tasks',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                Row(
                  children: const [
                    Icon(Icons.add, size: 20, color: Color(0xFF80129B)),
                    SizedBox(width: 4),
                    Text(
                      'Task',
                      style: TextStyle(color: Color(0xFF80129B), fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ],
            ),
          ),
          _taskItem('Prepare BOQ', 0.65, 'Emily Park', '12 Feb 2026', false),
          _taskItem('Estimate Material Cost', 0.65, 'Emily Park', '12 Feb 2026', false),
          _taskItem('Start Foundation construction', 0.65, 'Emily Park', '12 Feb 2026', false),
          _taskItem('Architectural Floor Plan', 0.65, 'Emily Park', '12 Feb 2026', true),
          _taskItem('Site Analysis', 0.65, 'Emily Park', '12 Feb 2026', true),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _taskItem(String title, double progress, String assignedTo, String dueDate, bool isChecked) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: isChecked ? const Color(0xFF421D5E) : Colors.grey[300]!, width: 2),
            ),
            child: CircleAvatar(
              radius: 6,
              backgroundColor: isChecked ? const Color(0xFF421D5E) : Colors.transparent,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: progress,
                          backgroundColor: const Color(0xFFF1F5F9),
                          color: const Color(0xFF3A0148),
                          minHeight: 6,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text('65%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF3A0148))),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    RichText(
                      text: TextSpan(
                        style: TextStyle(fontSize: 11, color: Colors.grey[600], fontFamily: 'Manrope'),
                        children: [
                          const TextSpan(text: 'Assigned To : '),
                          TextSpan(text: assignedTo, style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF64748B))),
                        ],
                      ),
                    ),
                    RichText(
                      text: TextSpan(
                        style: TextStyle(fontSize: 11, color: Colors.grey[600], fontFamily: 'Manrope'),
                        children: [
                          const TextSpan(text: 'Due Date : '),
                          TextSpan(text: dueDate, style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF64748B))),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Quick Stats', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 20),
          _statItem('Total Tasks', '5'),
          _statItem('Completed Tasks', '2'),
          _statItem('Team Size', '14'),
          _statItem('Milestones', '4'),
        ],
      ),
    );
  }

  Widget _statItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w500)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }

  Widget _buildActivityLog() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Activity Log', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 20),
          _activityItem('Structural drawing uploaded', 'Ardra (#I001)', 'Feb 1, 2026, 10:00 AM', const Color(0xFF80129B)),
          _activityItem('BOQ document uploaded', 'Amith (#I005)', 'Feb 1, 2026, 10:00 AM', const Color(0xFFFFC107)),
          _activityItem('Architectural floor plan submitted', 'Ziraj (#I005)', 'Feb 1, 2026, 10:00 AM', const Color(0xFF80129B)),
        ],
      ),
    );
  }

  Widget _activityItem(String title, String user, String time, Color dotColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 25),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
              ),
              Container(
                width: 1.5,
                height: 40,
                color: Colors.grey[200],
              ),
            ],
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(user, style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
                    Text(time, style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
