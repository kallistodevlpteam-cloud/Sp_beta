import 'package:flutter/material.dart';
import '../widgets/firm_home_header.dart';
import '../widgets/search_bar.dart';
import '../widgets/hive_services.dart';
import '../widgets/project_card.dart';
import '../widgets/action_required_card.dart';
import '../widgets/recent_activity_item.dart';
import '../widgets/app_drawer.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../widgets/service_area_banner.dart';

class FirmHomeScreen extends StatelessWidget {
  const FirmHomeScreen({super.key});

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
        homeRoute: '/firm-home',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FirmHomeHeader(
                firmName: 'Creative Designs Ltd.',
                location: 'Kochi, Kerala',
              ),
              const HomeSearchBar(),
              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: ServiceAreaBanner(location: 'Kochi, Kerala'),
              ),
              const HiveServicesSection(),
              
              _buildSectionTitle('Active Projects'),
              _projectCarousel(),

              _buildSectionTitle('Firm Action Items'),
              _actionItems(),

              _buildSectionTitle('Organization Activity'),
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
            homeRoute: '/firm-home',
            isSidebar: true,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FirmHomeHeader(
                    firmName: 'Creative Designs Ltd.',
                    location: 'Kochi, Kerala',
                    isDesktop: true,
                  ),
                  const SizedBox(height: 10),
                  const HomeSearchBar(),
                  const SizedBox(height: 24),
                  const ServiceAreaBanner(location: 'Kochi, Kerala'),
                  const HiveServicesSection(),
                  
                  _buildSectionTitle('Active Projects'),
                  _projectCarousel(),
                  
                  const SizedBox(height: 20),
                  _buildSectionTitle('Assigned Teams'),
                  _projectCarousel(),
                  
                  const SizedBox(height: 30),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSectionTitle('Firm Action Items'),
                            _actionItems(),
                          ],
                        ),
                      ),
                      const SizedBox(width: 30),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSectionTitle('Organization Activity'),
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
            subtitle: 'Architecture Design',
            progress: 0.75,
            location: 'Trivandrum, Kerala',
            dueDate: '18 Feb 2025',
            imageUrl: 'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?q=80&w=2070&auto=format&fit=crop',
          ),
          ProjectCard(
            title: 'Metro Hub',
            subtitle: 'Commercial Project',
            progress: 0.40,
            location: 'Ernakulam, Kerala',
            dueDate: '01 Mar 2025',
            imageUrl: 'https://images.unsplash.com/photo-1554435493-93422e8220c8?q=80&w=1936&auto=format&fit=crop',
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
            title: 'Bidding Window Closing',
            subtitle: 'Sky City Mall - Phase 2',
            timestamp: 'Today · 5:00 PM',
            onDetailsTap: () {},
          ),
          ActionRequiredCard(
            title: 'Company Profile Review',
            subtitle: 'Verification Pending',
            timestamp: 'Yesterday · 11:30 AM',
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
            text: 'New Contract Signed - Metro Hub',
            time: '1 hour ago',
          ),
          RecentActivityItem(
            svgPath: 'assets/images/icons/task.svg',
            text: '5 New Members Joined',
            time: '4 hours ago',
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
          TextButton(
            onPressed: () {},
            child: const Text(
              'Manage All',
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
