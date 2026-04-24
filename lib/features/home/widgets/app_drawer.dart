import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppDrawer extends StatelessWidget {
  final String activeItem;
  final String homeRoute;
  final bool isSidebar;

  const AppDrawer({
    super.key,
    this.activeItem = 'Home',
    this.homeRoute = '/individual-home',
    this.isSidebar = false,
  });

  @override
  Widget build(BuildContext context) {
    final Widget content = Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: isSidebar 
          ? const Border(right: BorderSide(color: Color(0xFFF0F0F0))) 
          : null,
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Drawer Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 16, 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Image.asset(
                    'assets/images/kallisto_logo.png',
                    height: 18,
                    fit: BoxFit.contain,
                  ),
                  if (!isSidebar)
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.black54),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // Navigation Items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _navItem(
                    context,
                    icon: Icons.home_outlined,
                    label: 'Home',
                    isActive: activeItem == 'Home',
                    onTap: () {
                      if (!isSidebar) Navigator.pop(context);
                      if (activeItem != 'Home') {
                         context.go(homeRoute);
                      }
                    },
                  ),
                  _navItem(
                    context,
                    icon: Icons.work_outline_rounded,
                    label: 'Hands',
                    isActive: activeItem == 'Hands',
                    onTap: () {
                      if (!isSidebar) Navigator.pop(context);
                      if (activeItem != 'Hands') {
                        context.go('/hands');
                      }
                    },
                  ),
                  _navItem(
                    context,
                    label: 'Kallisto Hub',
                    isActive: activeItem == 'Kallisto Hub',
                    customIcon: Container(
                      width: 20,
                      height: 20,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: activeItem == 'Kallisto Hub' ? const Color(0xFF421D5E) : Colors.transparent,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'K',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: activeItem == 'Kallisto Hub' ? Colors.white : const Color(0xFF4A5565),
                          fontFamily: 'Manrope',
                        ),
                      ),
                    ),
                    onTap: () {
                      if (!isSidebar) Navigator.pop(context);
                      if (activeItem != 'Kallisto Hub') {
                        context.go('/kallisto-hub');
                      }
                    },
                  ),
                  _navItem(
                    context,
                    icon: Icons.assignment_outlined,
                    label: 'Projects',
                    isActive: activeItem == 'Projects',
                    onTap: () {
                      if (!isSidebar) Navigator.pop(context);
                      if (activeItem != 'Projects') {
                        context.go('/projects');
                      }
                    },
                  ),
                  _navItem(
                    context,
                    icon: Icons.account_balance_wallet_outlined,
                    label: 'Finance',
                    isActive: activeItem == 'Finance',
                    onTap: () {
                      if (!isSidebar) Navigator.pop(context);
                      if (activeItem != 'Finance') {
                        context.go('/finance');
                      }
                    },
                  ),
                  _navItem(
                    context,
                    icon: Icons.folder_shared_outlined,
                    label: 'Portfolio',
                    isActive: activeItem == 'Portfolio',
                    onTap: () {
                      if (!isSidebar) Navigator.pop(context);
                      if (activeItem != 'Portfolio') {
                        context.go('/portfolio');
                      }
                    },
                  ),
                ],
              ),
            ),

            // Bottom Section
            const Divider(height: 1, thickness: 1, color: Color(0xFFF0F0F0)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  _navItem(
                    context,
                    icon: Icons.help_outline_rounded,
                    label: 'Tech Support',
                    isActive: false,
                  ),
                  _navItem(
                    context,
                    icon: Icons.settings_outlined,
                    label: 'Settings',
                    isActive: false,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    if (isSidebar) {
      return SizedBox(
        width: 280,
        child: content,
      );
    }

    return Drawer(
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      width: MediaQuery.of(context).size.width * 0.75,
      child: content,
    );
  }

  Widget _navItem(
    BuildContext context, {
    IconData? icon,
    String? svgPath,
    Widget? customIcon,
    required String label,
    required bool isActive,
    double iconSize = 22,
    VoidCallback? onTap,
  }) {
    final Color color = isActive ? const Color(0xFF421D5E) : const Color(0xFF4A5565);
    final Color bgColor = isActive ? const Color(0xFFFBF4FF) : Colors.transparent;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        leading: customIcon ?? (svgPath != null
            ? Container(
                width: iconSize + 6,
                padding: const EdgeInsets.all(2),
                child: Image.asset(svgPath, color: color, fit: BoxFit.contain),
              )
            : Icon(icon, color: color, size: iconSize)),
        title: Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 15,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
            fontFamily: 'Manrope',
          ),
        ),
        onTap: onTap ?? () {
          if (!isSidebar) Navigator.pop(context);
        },
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        trailing: isActive && isSidebar
          ? Container(
              width: 3,
              height: 24,
              decoration: BoxDecoration(
                color: const Color(0xFF421D5E),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(2),
                  bottomLeft: Radius.circular(2),
                ),
              ),
            )
          : null,
      ),
    );
  }
}
