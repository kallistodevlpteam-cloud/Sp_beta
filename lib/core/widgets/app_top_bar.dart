import 'package:flutter/material.dart';

class AppTopBar extends StatelessWidget {
  final String location;
  final String? profileImageUrl;
  final bool isDesktop;

  const AppTopBar({
    super.key,
    required this.location,
    this.profileImageUrl,
    this.isDesktop = false,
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
          // Menu Icon
          if (!isDesktop)
            Builder(
              builder: (context) => IconButton(
                onPressed: () => Scaffold.of(context).openDrawer(),
                icon: const Icon(Icons.menu, color: Colors.black, size: 24),
              ),
            ),

          if (isDesktop) const SizedBox(width: 24), 

          _locationSelector(),
          _actions(),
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

  Widget _actions() {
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
    );
  }
}
