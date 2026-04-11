import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
class AppTopBar extends StatelessWidget {
  final String location;
  final String? profileImageUrl;
  final bool isDesktop;
  final VoidCallback? onMenuPressed;

  const AppTopBar({
    super.key,
    required this.location,
    this.profileImageUrl,
    this.isDesktop = false,
    this.onMenuPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: isDesktop
          ? const EdgeInsets.fromLTRB(40, 20, 40, 20)
          : const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (!isDesktop)
            IconButton(
              onPressed: onMenuPressed ?? () => Scaffold.of(context).openDrawer(),
              icon: const Icon(Icons.menu, color: Colors.black, size: 24),
            ),
          if (isDesktop) const SizedBox(width: 24),
          _locationSelector(),
          _actions(context),
        ],
      ),
    );
  }

  Widget _locationSelector() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.location_on, size: 18, color: Color(0xFF7B61FF)),
        const SizedBox(width: 4),
        Text(
          location,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Colors.black,
            fontFamily: 'Manrope',
          ),
        ),
        Icon(Icons.arrow_drop_down, size: 20, color: Colors.grey[700]),
      ],
    );
  }

  Widget _actions(BuildContext context) {
    return Row(
      children: [
        Container(
          height: 42,
          width: 42,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFF1F5F9)),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Icon(Icons.notifications_none_outlined, size: 22, color: Colors.black),
              Positioned(
                right: 12,
                top: 12,
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: Color(0xFFEF4444),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        PopupMenuButton<String>(
          offset: const Offset(0, 50),
          position: PopupMenuPosition.under,
          elevation: 10,
          shadowColor: Colors.black12,
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: const Color(0xFFF1F5F9),
                backgroundImage: profileImageUrl != null
                    ? NetworkImage(profileImageUrl!)
                    : const NetworkImage('https://images.unsplash.com/photo-1494790108377-be9c29b29330?q=80&w=1974&auto=format&fit=crop'),
              ),
              if (isDesktop) ...[
                const SizedBox(width: 6),
                const Icon(Icons.keyboard_arrow_down, size: 18, color: Color(0xFF64748B)),
              ],
            ],
          ),
          onSelected: (value) async {
            if (value == 'My Profile') {
              context.push('/profile');
            } else if (value == 'Logout') {
              // Handle logout safely
              if (context.mounted) {
                // Ignore actual backend logout for now, just clear routing
                context.go('/login');
              }
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              enabled: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundImage: profileImageUrl != null
                          ? NetworkImage(profileImageUrl!)
                          : const NetworkImage('https://images.unsplash.com/photo-1494790108377-be9c29b29330?q=80&w=1974&auto=format&fit=crop'),
                    ),
                    const SizedBox(width: 12),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Alexa Mathew',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),
                        Text(
                          'Super Admin',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const PopupMenuDivider(),
            _buildMenuItem(Icons.person_outline, 'My Profile'),
            _buildMenuItem(Icons.help_outline, 'Help & Support'),
            const PopupMenuDivider(),
            _buildMenuItem(Icons.logout, 'Logout', isDestructive: true),
          ],
        ),
      ],
    );
  }

  PopupMenuItem<String> _buildMenuItem(IconData icon, String label, {bool isDestructive = false}) {
    return PopupMenuItem<String>(
      value: label,
      child: Row(
        children: [
          Icon(icon, size: 20, color: isDestructive ? const Color(0xFFEF4444) : const Color(0xFF64748B)),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isDestructive ? const Color(0xFFEF4444) : Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}
