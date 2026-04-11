import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class BOQListView extends StatelessWidget {
  const BOQListView({super.key});

  @override
  Widget build(BuildContext context) {
    // Mock data for BOQs
    final List<Map<String, dynamic>> boqs = [
      {
        'id': 'BOQ-2026-001',
        'project': 'Skyline Apartment',
        'location': 'Trivandrum, Kerala',
        'phase': 'Phase 1 / 5',
        'progress': 0.0,
        'status': 'Ordered',
        'color': const Color(0xFFF3E5F5),
        'textColor': const Color(0xFF421D5E),
      },
      {
        'id': 'BOQ-2026-001',
        'project': 'Skyline Apartment',
        'location': 'Trivandrum, Kerala',
        'phase': 'Phase 1 / 5',
        'progress': 0.0,
        'status': '',
        'color': Colors.transparent,
        'textColor': Colors.transparent,
      },
      {
        'id': 'BOQ-2026-001',
        'project': 'Skyline Apartment',
        'location': 'Trivandrum, Kerala',
        'phase': 'Phase 1 / 5',
        'progress': 0.0,
        'status': 'Ordered',
        'color': const Color(0xFFF3E5F5),
        'textColor': const Color(0xFF421D5E),
      },
      {
        'id': 'BOQ-2026-001',
        'project': 'Skyline Apartment',
        'location': 'Trivandrum, Kerala',
        'phase': 'Phase 1 / 5',
        'progress': 0.0,
        'status': '',
        'color': Colors.transparent,
        'textColor': Colors.transparent,
      },
    ];

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: boqs.length,
      itemBuilder: (context, index) {
        final boq = boqs[index];
        return GestureDetector(
          onTap: () {
            context.push('/boq-detail', extra: boq);
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFEEEEEE)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                // Image
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?q=80&w=2070&auto=format&fit=crop',
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
                // Contents
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            boq['id'],
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF757575),
                            ),
                          ),
                          if (boq['status'].isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: boq['color'],
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                boq['status'],
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: boq['textColor'],
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        boq['project'],
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E1E1E),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, size: 12, color: Color(0xFF757575)),
                          const SizedBox(width: 4),
                          Text(
                            boq['location'],
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF757575),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            boq['phase'],
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF757575),
                            ),
                          ),
                          const Text(
                            '0%',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF421D5E),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: const LinearProgressIndicator(
                          value: 0.05, // Visible tiny progress as per mockup
                          backgroundColor: Color(0xFFF5F5F5),
                          color: Color(0xFF421D5E),
                          minHeight: 3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
