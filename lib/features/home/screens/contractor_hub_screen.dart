import 'package:flutter/material.dart';
import '../widgets/role_drawer.dart';
import '../../../core/widgets/app_top_bar.dart';

class ContractorHubScreen extends StatefulWidget {
  const ContractorHubScreen({super.key});

  @override
  State<ContractorHubScreen> createState() => _ContractorHubScreenState();
}

class _ContractorHubScreenState extends State<ContractorHubScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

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
                RoleDrawer.sidebar(context, activeItem: 'Kallisto Hub'),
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
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0.0, end: 1.0),
                              duration: const Duration(milliseconds: 700),
                              curve: Curves.easeOutBack,
                              builder: (_, v, child) => Opacity(
                                opacity: v.clamp(0.0, 1.0),
                                child: Transform.scale(scale: 0.6 + 0.4 * v, child: child),
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(24),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFFBF4FF),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.hub_outlined,
                                  size: 64,
                                  color: Color(0xFF421D5E),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            AnimatedBuilder(
                              animation: CurvedAnimation(
                                parent: _ctrl,
                                curve: const Interval(0.3, 0.8, curve: Curves.easeOutCubic),
                              ),
                              builder: (_, __) {
                                final v = CurvedAnimation(parent: _ctrl, curve: const Interval(0.3, 0.8, curve: Curves.easeOutCubic)).value;
                                return Opacity(
                                  opacity: v,
                                  child: Transform.translate(offset: Offset(0, 20 * (1 - v)), child: const Text(
                                    'Contractor Hub',
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF1E293B),
                                      fontFamily: 'Manrope',
                                    ),
                                  )),
                                );
                              },
                            ),
                            const SizedBox(height: 12),
                            AnimatedBuilder(
                              animation: CurvedAnimation(
                                parent: _ctrl,
                                curve: const Interval(0.5, 1.0, curve: Curves.easeOutCubic),
                              ),
                              builder: (_, __) {
                                final v = CurvedAnimation(parent: _ctrl, curve: const Interval(0.5, 1.0, curve: Curves.easeOutCubic)).value;
                                return Opacity(
                                  opacity: v,
                                  child: Transform.translate(offset: Offset(0, 16 * (1 - v)), child: const Text(
                                    'Specialized hub for Contractor procurement and management.\nComing Soon.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Color(0xFF64748B),
                                      fontFamily: 'Manrope',
                                    ),
                                  )),
                                );
                              },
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
