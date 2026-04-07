import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../home/widgets/app_drawer.dart';
import '../../home/widgets/project_card.dart';
import '../widgets/add_project_dialog.dart';
import '../../../core/widgets/app_top_bar.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  String selectedFilter = 'All';

  final List<Map<String, dynamic>> projects = [
    {
      'title': 'Skyline Appartments',
      'subtitle': 'Ground Floor Plan',
      'progress': 0.65,
      'location': 'Trivandrum, Kerala',
      'dueDate': '18 Feb 2025',
      'imageUrl': 'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?q=80&w=2070&auto=format&fit=crop',
      'isCompleted': false,
    },
    {
      'title': 'Skyline Appartments',
      'subtitle': 'Ground Floor Plan',
      'progress': 0.65,
      'location': 'Trivandrum, Kerala',
      'dueDate': '18 Feb 2025',
      'imageUrl': 'https://images.unsplash.com/photo-1497366216548-37526070297c?q=80&w=2070&auto=format&fit=crop',
      'isCompleted': false,
    },
    {
      'title': 'Skyline Appartments',
      'subtitle': 'Ground Floor Plan',
      'progress': 0.65,
      'location': 'Trivandrum, Kerala',
      'dueDate': '18 Feb 2025',
      'imageUrl': 'https://images.unsplash.com/photo-1497366811353-6870744d04b2?q=80&w=2070&auto=format&fit=crop',
      'isCompleted': false,
    },
    {
      'title': 'Skyline Appartments',
      'subtitle': '12 Milestones Completed',
      'progress': 1.0,
      'location': 'Trivandrum, Kerala',
      'dueDate': '09/02/2026',
      'imageUrl': 'https://images.unsplash.com/photo-1545324418-cc1a3fa10c00?q=80&w=1935&auto=format&fit=crop',
      'isCompleted': true,
      'completionDate': '09/02/2026',
    },
    {
      'title': 'Skyline Appartments',
      'subtitle': '12 Milestones Completed',
      'progress': 1.0,
      'location': 'Trivandrum, Kerala',
      'dueDate': '09/02/2026',
      'imageUrl': 'https://images.unsplash.com/photo-1512917774080-9991f1c4c750?q=80&w=2070&auto=format&fit=crop',
      'isCompleted': true,
      'completionDate': '09/02/2026',
    },
    {
      'title': 'Skyline Appartments',
      'subtitle': '12 Milestones Completed',
      'progress': 1.0,
      'location': 'Trivandrum, Kerala',
      'dueDate': '09/02/2026',
      'imageUrl': 'https://images.unsplash.com/photo-1497366216548-37526070297c?q=80&w=2070&auto=format&fit=crop',
      'isCompleted': true,
      'completionDate': '09/02/2026',
    },
  ];

  @override
  Widget build(BuildContext context) {
    bool isWideScreen = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      drawer: isWideScreen ? null : const AppDrawer(activeItem: 'Projects'),
      body: SafeArea(
        child: Row(
          children: [
            if (isWideScreen)
              const AppDrawer(activeItem: 'Projects', isSidebar: true),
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
                              
                              return GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: crossAxisCount,
                                  crossAxisSpacing: 20,
                                  mainAxisSpacing: 20,
                                  childAspectRatio: crossAxisCount == 3 ? 1.0 : (crossAxisCount == 2 ? 0.95 : 0.9),
                                ),
                                itemCount: projects.length,
                                itemBuilder: (context, index) {
                                  final project = projects[index];
                                  if (selectedFilter != 'All') {
                                    if (selectedFilter == 'Active' && project['isCompleted']) return const SizedBox.shrink();
                                    if (selectedFilter == 'Completed' && !project['isCompleted']) return const SizedBox.shrink();
                                  }
                                  return ProjectCard(
                                    title: project['title'],
                                    subtitle: project['subtitle'],
                                    progress: project['progress'],
                                    location: project['location'],
                                    dueDate: project['dueDate'],
                                    imageUrl: project['imageUrl'],
                                    isFullWidth: true,
                                    isCompleted: project['isCompleted'],
                                    completionDate: project['completionDate'],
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
          ? FloatingActionButton(
              onPressed: () => context.push('/create-project'),
              backgroundColor: Colors.black,
              shape: const CircleBorder(),
              child: const Icon(Icons.add, color: Colors.white, size: 30),
            )
          : null,
    );
  }

  Widget _addProjectButton(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () {
        showDialog(
          context: context,
          builder: (context) => const AddProjectDialog(),
        );
      },
      icon: const Icon(Icons.add, color: Colors.white, size: 20),
      label: const Text(
        'Add Project',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.black,
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        elevation: 0,
      ),
    );
  }

  Widget _filterChip(String label) {
    final isSelected = selectedFilter == label;
    return GestureDetector(
      onTap: () => setState(() => selectedFilter = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 12),
        margin: const EdgeInsets.only(right: 5),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF3E8FF) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? const Color(0xFF80129B) : const Color(0xFF64748B),
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
            fontSize: 14,
            fontFamily: 'Manrope',
          ),
        ),
      ),
    );
  }
}
