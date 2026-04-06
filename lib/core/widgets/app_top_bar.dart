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
          ? const EdgeInsets.fromLTRB(0, 20, 20, 20)
          : const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Menu Icon
          if (!isDesktop)
            Builder(
              builder: (context) => GestureDetector(
                onTap: () => Scaffold.of(context).openDrawer(),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.only(right: 20, top: 10, bottom: 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                          width: 22,
                          height: 2.5,
                          decoration: BoxDecoration(
                              color: const Color(0xFF4A5565),
                              borderRadius: BorderRadius.circular(1))),
                      const SizedBox(height: 5),
                      Container(
                          width: 22,
                          height: 2.5,
                          decoration: BoxDecoration(
                              color: const Color(0xFF4A5565),
                              borderRadius: BorderRadius.circular(1))),
                      const SizedBox(height: 5),
                      Container(
                          width: 22,
                          height: 2.5,
                          decoration: BoxDecoration(
                              color: const Color(0xFF4A5565),
                              borderRadius: BorderRadius.circular(1))),
                    ],
                  ),
                ),
              ),
            ),

          _locationSelector(),
          _actions(),
        ],
      ),
    );
  }

  Widget _locationSelector() {
    return Row(
      children: [
        const Icon(Icons.location_on_outlined,
            size: 18, color: Color(0xFF6DB88A)),
        const SizedBox(width: 4),
        Text(
          location,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const Icon(Icons.keyboard_arrow_down, size: 18, color: Colors.black54),
      ],
    );
  }

  Widget _actions() {
    return Row(
      children: [
        Stack(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFEEEEEE)),
              ),
              child: const Icon(Icons.notifications_outlined,
                  size: 24, color: Colors.black87),
            ),
            Positioned(
              right: 8,
              top: 8,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 12),
        CircleAvatar(
          radius: 20,
          backgroundColor: Colors.grey[200],
          backgroundImage: profileImageUrl != null
              ? NetworkImage(profileImageUrl!)
              : null,
          child: profileImageUrl == null
              ? const Icon(Icons.person, color: Colors.grey)
              : null,
        ),
        if (isDesktop) ...[
          const SizedBox(width: 4),
          const Icon(Icons.keyboard_arrow_down, size: 18, color: Colors.black54),
        ],
      ],
    );
  }
}
