import 'package:flutter/material.dart';
import '../widgets/home_header.dart';
import '../widgets/search_bar.dart';
import '../widgets/hive_services.dart';
import '../widgets/project_card.dart';
import '../widgets/action_required_card.dart';
import '../widgets/recent_activity_item.dart';
import '../widgets/app_drawer.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../widgets/service_area_banner.dart';
import '../../../../core/providers/auth_provider.dart';
import 'package:provider/provider.dart';

class IndividualHomeScreen extends StatelessWidget {
  const IndividualHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobile: (context) => _buildMobile(context),
      desktop: (context) => _buildDesktop(context),
    );
  }

  Widget _buildMobile(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      drawer: const AppDrawer(
        activeItem: 'Home',
        homeRoute: '/individual-home',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeHeader(
                userName: context.watch<AuthProvider>().user?.fullName ?? 'User',
                location: 'Kochi, Kerala',
              ),
              const HomeSearchBar(),
              const HiveServicesSection(),
              
              _buildSectionTitle('Assigned Projects'),
              _projectCarousel(),

              _buildSectionTitle('Live Projects', showLiveIcon: true),
              _projectCarousel(),

              _buildSectionTitle('Action Required'),
              _actionItems(),

              _buildSectionTitle('Recent Activity'),
              _recentActivityItems(),
              
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDesktop(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: Row(
        children: [
          const AppDrawer(
            activeItem: 'Home',
            homeRoute: '/individual-home',
            isSidebar: true,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HomeHeader(
                    userName: context.watch<AuthProvider>().user?.fullName ?? 'User',
                    location: 'Kochi, Kerala',
                    isDesktop: true,
                  ),
                  const SizedBox(height: 10),
                  const HomeSearchBar(),
                  const SizedBox(height: 30),
                  const ServiceAreaBanner(location: 'Kochi, Kerala'),
                  const SizedBox(height: 30),
                  const HiveServicesSection(),
                  
                  _buildSectionTitle('Assigned Projects'),
                  _projectCarousel(),
                  
                  const SizedBox(height: 20),
                  _buildSectionTitle('Live Projects', showLiveIcon: true),
                  _projectCarousel(),
                  
                  const SizedBox(height: 30),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSectionTitle('Action Required'),
                            _actionItems(),
                          ],
                        ),
                      ),
                      const SizedBox(width: 30),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSectionTitle('Recent Activity'),
                            _recentActivityItems(),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 50),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _projectCarousel() {
    return SizedBox(
      height: 310,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        physics: const BouncingScrollPhysics(),
        children: const [
          ProjectCard(
            title: 'Skyline Apartments',
            subtitle: 'Ground Floor Plan',
            progress: 0.65,
            location: 'Trivandrum, Kerala',
            dueDate: '18 Feb 2025',
            imageUrl: 'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?q=80&w=2070&auto=format&fit=crop',
          ),
          ProjectCard(
            title: 'Villa Azure',
            subtitle: 'Structural Design',
            progress: 0.30,
            location: 'Kochi, Kerala',
            dueDate: '25 Feb 2025',
            imageUrl: 'https://images.unsplash.com/photo-1545324418-cc1a3fa10c00?q=80&w=1935&auto=format&fit=crop',
          ),
        ],
      ),
    );
  }

  Widget _actionItems() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          ActionRequiredCard(
            title: 'Client requested revision',
            subtitle: 'Skyline Heights',
            timestamp: '15 Feb 2025 · 10:30 AM',
            onDetailsTap: () {},
          ),
          ActionRequiredCard(
            title: 'Milestone approval pending',
            subtitle: 'Foundation quality check',
            timestamp: '16 Feb 2025 · 3:00 PM',
            onDetailsTap: () {},
          ),
          ActionRequiredCard(
            title: 'Payment verification needed',
            subtitle: 'Interior progress review',
            timestamp: '18 Feb 2025 · 11:00 AM',
            onDetailsTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _recentActivityItems() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: const [
          RecentActivityItem(
            svgPath: 'assets/images/icons/tick.svg',
            text: 'BOQ Approved - Skyline Heights',
            time: '2 hours ago',
          ),
          RecentActivityItem(
            svgPath: 'assets/images/icons/pin.svg',
            text: 'Site Visit Scheduled - Villa Azure',
            time: '5 hours ago',
          ),
          RecentActivityItem(
            svgPath: 'assets/images/icons/task.svg',
            text: 'Task Assigned - Electrical Work',
            time: 'Yesterday',
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, {bool showLiveIcon = false}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Manrope',
                  color: Colors.black,
                ),
              ),
              if (showLiveIcon) ...[
                const SizedBox(width: 8),
                const Icon(Icons.sensors_rounded, color: Colors.green, size: 18),
              ],
            ],
          ),
          TextButton(
            onPressed: () {},
            child: const Text(
              'View All',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF7B61FF),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
