import 'package:flutter/material.dart';

class CategoryChips extends StatefulWidget {
  const CategoryChips({super.key});

  @override
  State<CategoryChips> createState() => _CategoryChipsState();
}

class _CategoryChipsState extends State<CategoryChips> {
  final List<String> categories = [
    'All',
    'Design',
    'Engineering',
    'Documntation',
    'Estimation',
    'Budgeting'
  ];

  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: List.generate(categories.length, (index) {
          final isSelected = selectedIndex == index;
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedIndex = index;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFF1F0FF) : const Color(0xFFF8F8F8),
                  borderRadius: BorderRadius.circular(8),
                  border: isSelected 
                    ? Border.all(color: const Color(0xFF7B61FF).withOpacity(0.2)) 
                    : null,
                ),
                child: Text(
                  categories[index],
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? const Color(0xFF7B61FF) : const Color(0xFF9E9E9E),
                    fontFamily: 'Manrope',
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
