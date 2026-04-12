import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AdminSidebar extends StatelessWidget {
  final String activeItem;
  final bool isSidebar;

  const AdminSidebar({
    super.key,
    required this.activeItem,
    this.isSidebar = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      height: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Column(
        children: [
          _buildLogo(),
          const SizedBox(height: 20),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _buildMenuItem(context, Icons.home_outlined, 'Home', '/admin-home'),
                _buildMenuItem(context, Icons.work_outline, 'Hands', '/admin-hands'),
                _buildMenuItem(context, null, 'Kallisto Hub', '/admin-hub', isHub: true),
                _buildMenuItem(context, Icons.corporate_fare_outlined, 'Projects', '/admin-projects'),
                _buildMenuItem(context, Icons.savings_outlined, 'Finance', '/admin-finance'),
                _buildMenuItem(context, Icons.badge_outlined, 'Portfolio', '/admin-portfolio'),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            child: Column(
              children: [
                _buildMenuItem(context, Icons.help_outline, 'Tech Support', '/support'),
                _buildMenuItem(context, Icons.settings_outlined, 'Settings', '/settings'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 20),
      alignment: Alignment.centerLeft,
      child: Image.asset(
        'assets/images/kallisto_logo.png',
        height: 18,
        fit: BoxFit.contain,
      ),
    );
  }

  Widget _buildMenuItem(BuildContext context, IconData? icon, String title, String route, {bool isHub = false}) {
    final bool isActive = activeItem == title;
    final bool isComingSoon = !['Kallisto Hub'].contains(title);

    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFFFBF4FF) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Stack(
        children: [
          if (isActive)
            Positioned(
              right: 0,
              top: 10,
              bottom: 10,
              child: Container(
                width: 3,
                decoration: const BoxDecoration(
                  color: Color(0xFF421D5E),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(4),
                    bottomLeft: Radius.circular(4),
                  ),
                ),
              ),
            ),
          ListTile(
            dense: true,
            visualDensity: VisualDensity.compact,
            onTap: isComingSoon 
                ? () => _showComingSoon(context)
                : () => context.go(route),
            horizontalTitleGap: 12,
            minLeadingWidth: 0,
            leading: isHub 
              ? Container(
                  width: 20,
                  height: 20,
                  alignment: Alignment.center,
                  child: Text(
                    'K',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: isActive ? const Color(0xFF421D5E) : const Color(0xFF64748B),
                      fontFamily: 'Manrope',
                    ),
                  ),
                )
              : Icon(
                  icon,
                  size: 20,
                  color: isActive ? const Color(0xFF421D5E) : const Color(0xFF64748B),
                ),
            title: Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive ? const Color(0xFF421D5E) : const Color(0xFF1E293B),
                fontFamily: 'Manrope',
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('This feature is coming soon!'),
        duration: Duration(seconds: 2),
      ),
    );
  }
}
