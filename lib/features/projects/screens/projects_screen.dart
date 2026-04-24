import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../home/widgets/role_drawer.dart';
import '../../home/widgets/project_card.dart';
import '../widgets/add_project_dialog.dart';
import '../widgets/edit_project_dialog.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/providers/project_provider.dart';
import '../../../core/widgets/animated_action_button.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  String selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    bool isWideScreen = MediaQuery.of(context).size.width > 900;
    final projectProvider = context.watch<ProjectProvider>();
    final projects = projectProvider.projects;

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
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Projects',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: Colors.black,
                              fontFamily: 'Manrope',
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Streamline your project planning and execution',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                              fontFamily: 'Manrope',
                            ),
                          ),
                          const SizedBox(height: 25),
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  height: 54,
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: const Color(0xFFF1F5F9)),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.search, color: Colors.grey[400], size: 22),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: TextField(
                                          decoration: InputDecoration(
                                            hintText: 'Search Projects...',
                                            hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14, fontFamily: 'Manrope'),
                                            border: InputBorder.none,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 15),
                              Container(
                                height: 54,
                                width: 54,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: const Color(0xFFF1F5F9)),
                                ),
                                child: Icon(Icons.tune_rounded, color: Colors.grey[600], size: 22),
                              ),
                              if (isWideScreen) ...[
                                const SizedBox(width: 15),
                                _addProjectButton(context),
                              ],
                            ],
                          ),
                          const SizedBox(height: 25),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFF1F5F9)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _filterChip('All'),
                                _filterChip('Active'),
                                _filterChip('Completed'),
                              ],
                            ),
                          ),
                          const SizedBox(height: 30),
                          if (projectProvider.isLoading && projects.isEmpty)
                             const Center(child: Padding(
                               padding: EdgeInsets.all(50.0),
                               child: CircularProgressIndicator(color: Colors.black),
                             ))
                          else if (projects.isEmpty)
                             Center(
                               child: Padding(
                                 padding: const EdgeInsets.all(50.0),
                                 child: Column(
                                   children: [
                                     Icon(Icons.folder_open_outlined, size: 60, color: Colors.grey[300]),
                                     const SizedBox(height: 16),
                                     Text('No projects found', style: TextStyle(color: Colors.grey[400], fontSize: 16)),
                                   ],
                                 ),
                               ),
                             )
                          else
                          LayoutBuilder(
                            builder: (context, constraints) {
                              int crossAxisCount;
                              if (constraints.maxWidth > 800) {
                                crossAxisCount = 3;
                              } else if (constraints.maxWidth > 550) {
                                crossAxisCount = 2;
                              } else {
                                crossAxisCount = 1;
                              }
                              
                              final filteredProjects = projects.where((p) {
                                if (selectedFilter == 'All') return true;
                                if (selectedFilter == 'Active') return p.status == 'Active';
                                if (selectedFilter == 'Completed') return p.status == 'Completed';
                                return true;
                              }).toList();

                              return GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: crossAxisCount,
                                  crossAxisSpacing: 20,
                                  mainAxisSpacing: 20,
                                  childAspectRatio: crossAxisCount == 3 ? 1.0 : (crossAxisCount == 2 ? 0.95 : 0.9),
                                ),
                                itemCount: filteredProjects.length,
                                itemBuilder: (context, index) {
                                  final project = filteredProjects[index];
                                  return AnimatedListItem(
                                    index: index,
                                    child: ProjectCard(
                                      title: project.title,
                                      subtitle: project.description.isNotEmpty ? project.description : 'Ground Floor Plan',
                                      progress: project.progress,
                                      location: project.location,
                                      dueDate: project.dueDate != null ? '${project.dueDate!.day} ${_getMonthName(project.dueDate!.month)} ${project.dueDate!.year}' : 'No due date',
                                      imageUrl: project.imageUrl ?? 'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?q=80&w=2070&auto=format&fit=crop',
                                      isFullWidth: true,
                                      isCompleted: project.status == 'Completed',
                                      completionDate: project.status == 'Completed' ? 'Just now' : null,
                                      projectId: project.id,
                                      onEdit: () {
                                        if (isWideScreen) {
                                          showDialog(
                                            context: context,
                                            builder: (_) => EditProjectDialog(project: project),
                                          );
                                        } else {
                                          context.push('/edit-project/${project.id}', extra: project);
                                        }
                                      },
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                          const SizedBox(height: 50),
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
      floatingActionButton: !isWideScreen
          ? AnimatedFAB(
              onPressed: () => context.push('/create-project'),
              backgroundColor: Colors.black,
              icon: Icons.add,
            )
          : null,
    );
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }
  Widget _addProjectButton(BuildContext context) {
    return AnimatedActionButton(
      onPressed: () {
        showDialog(
          context: context,
          builder: (context) => const AddProjectDialog(),
        );
      },
      icon: const Icon(Icons.add, size: 20),
      label: const Text('Add Project'),
      backgroundColor: Colors.black,
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 18),
    );
  }

  Widget _filterChip(String label) {
    final isSelected = selectedFilter == label;
    return GestureDetector(
      onTap: () => setState(() => selectedFilter = label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 12),
        margin: const EdgeInsets.only(right: 5),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF3E8FF) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF80129B).withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 250),
          style: TextStyle(
            color: isSelected ? const Color(0xFF80129B) : const Color(0xFF64748B),
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
            fontSize: 14,
            fontFamily: 'Manrope',
          ),
          child: Text(label),
        ),
      ),
    );
  }
}
