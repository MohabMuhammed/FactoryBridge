import 'package:flutter/material.dart';
import 'constants/colors.dart';

class CategoryResultsScreen extends StatelessWidget {
  static const routeName = '/category-results';

  final String categoryName;

  const CategoryResultsScreen({super.key, required this.categoryName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(categoryName),
        backgroundColor: AppColors.primaryBlue,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Category results',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryBlue,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Showing listings for "$categoryName". This page is ready to display filtered results from the category once the backend or category-specific view is implemented.',
              style: const TextStyle(fontSize: 16, height: 1.4),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Center(
                child: Icon(
                  Icons.category,
                  size: 92,
                  color: AppColors.lightBlue,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
