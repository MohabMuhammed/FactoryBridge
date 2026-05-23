import 'package:flutter/material.dart';
import 'package:factorybridge/constants/colors.dart';
import 'help_data.dart';
import 'article_detail_screen.dart';

class ArticlesListScreen extends StatelessWidget {
  final HelpCategory category;
  const ArticlesListScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Help Center",
          style: TextStyle(
            color: Color(0xFF2D3142),
            fontWeight: FontWeight.bold,
            fontFamily: 'Crimson',
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: AppColors.iconBlue),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(35),
            topRight: Radius.circular(35),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(20, 25, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F2F2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    category.icon,
                    color: AppColors.iconBlue,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.title,
                        style: const TextStyle(
                          fontFamily: 'Crimson',
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                          color: Color(0xFF2D3142),
                        ),
                      ),
                      Text(
                        category.description,
                        style: const TextStyle(
                          fontFamily: 'Crimson',
                          fontSize: 13,
                          color: Colors.black45,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              '${category.articles.length} articles',
              style: const TextStyle(
                fontFamily: 'Crimson',
                fontSize: 13,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 8),
            const Divider(height: 1),

            // List of articles
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.only(top: 8, bottom: 24),
                itemCount: category.articles.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final article = category.articles[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      article.title,
                      style: const TextStyle(
                        fontFamily: 'Crimson',
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: Color(0xFF2D3142),
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        article.summary,
                        style: const TextStyle(
                          fontFamily: 'Crimson',
                          fontSize: 13,
                          color: Colors.black54,
                        ),
                      ),
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: AppColors.iconBlue,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ArticleDetailScreen(article: article),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
