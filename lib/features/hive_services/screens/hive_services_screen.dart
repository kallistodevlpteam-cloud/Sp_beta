import 'package:flutter/material.dart';
import '../widgets/category_chips.dart';
import '../widgets/hive_service_card.dart';
import '../../home/widgets/search_bar.dart';
import '../../home/widgets/app_drawer.dart';
import '../../../core/widgets/app_top_bar.dart';

class HiveServicesScreen extends StatelessWidget {
  const HiveServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      drawer: const AppDrawer(
        activeItem: 'Hive Services',
        homeRoute: '/individual-home',
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppTopBar(
              location: 'Kochi, Kerala',
            ),
            
            // Title and Subtitle
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: Text(
                'Hive Services',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Manrope',
                  color: Colors.black,
                  letterSpacing: -0.5,
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Text(
                'Access professional construction services',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF6B7280),
                  fontFamily: 'Manrope',
                ),
              ),
            ),

            const HomeSearchBar(),
            const CategoryChips(),

            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                children: [
                  HiveServiceCard(
                    title: 'BOQ Preparation',
                    description: 'Create detailed bill of quantities for projects',
                    svgPath: 'assets/images/icons/boq.svg',
                    onStartTask: () {},
                  ),
                  HiveServiceCard(
                    title: 'MEP Drawings',
                    description: 'Mechanical, Electrical & Plumbing plans',
                    svgPath: 'assets/images/icons/mep.svg',
                    onStartTask: () {},
                  ),
                  HiveServiceCard(
                    title: 'Structural Drawings',
                    description: 'Foundation & structural engineering plans',
                    svgPath: 'assets/images/icons/project.svg', 
                    onStartTask: () {},
                  ),
                  HiveServiceCard(
                    title: 'Working Drawings',
                    description: 'Detailed construction and execution drawings',
                    svgPath: 'assets/images/icons/draw.svg',
                    onStartTask: () {},
                  ),
                  HiveServiceCard(
                    title: 'Shop Drawings',
                    description: 'Fabrication and installation details',
                    svgPath: 'assets/images/icons/shop.svg',
                    onStartTask: () {},
                  ),
                  HiveServiceCard(
                    title: 'Quantity Take-off',
                    description: 'Material quantity estimation from drawings',
                    svgPath: 'assets/images/icons/quatity.svg', 
                    onStartTask: () {},
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
