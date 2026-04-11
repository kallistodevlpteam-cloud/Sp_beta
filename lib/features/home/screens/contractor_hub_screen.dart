import 'package:flutter/material.dart';
import '../widgets/labour_contractor_drawer.dart';
import '../../../core/widgets/app_top_bar.dart';

class ContractorHubScreen extends StatelessWidget {
  const ContractorHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = constraints.maxWidth > 1100;

        return Scaffold(
          backgroundColor: const Color(0xFFFAFAFA),
          body: Row(
            children: [
              if (isDesktop)
                const LabourContractorDrawer(
                  activeItem: 'Kallisto Hub',
                  isSidebar: true,
                ),
              Expanded(
                child: Column(
                  children: [
                    AppTopBar(
                      location: 'Kochi, Kerala',
                      isDesktop: isDesktop,
                    ),
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFBF4FF),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.hub_outlined,
                                size: 64,
                                color: Color(0xFF421D5E),
                              ),
                            ),
                            const SizedBox(height: 24),
                            const Text(
                              'Contractor Hub',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF1E293B),
                                fontFamily: 'Manrope',
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Specialized hub for Contractor procurement and management.\nComing Soon.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                color: Color(0xFF64748B),
                                fontFamily: 'Manrope',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
