import 'package:flutter/material.dart';
import 'package:factorybridge/constants/colors.dart';
import 'help_data.dart';

class ArticleDetailScreen extends StatelessWidget {
  final HelpArticle article;
  const ArticleDetailScreen({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBlue,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Article",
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 28, 22, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // العنوان
              Text(
                article.title,
                style: const TextStyle(
                  fontFamily: 'Crimson',
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                  color: Color(0xFF2D3142),
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 10),

              // ملخص بسيط
              Text(
                article.summary,
                style: const TextStyle(
                  fontFamily: 'Crimson',
                  fontSize: 14,
                  color: Colors.black54,
                  fontStyle: FontStyle.italic,
                ),
              ),

              const SizedBox(height: 22),
              const Divider(height: 1),
              const SizedBox(height: 22),

              // المحتوى - فقرات
              ...article.content.split('\n\n').map((paragraph) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    paragraph.trim(),
                    style: const TextStyle(
                      fontFamily: 'Crimson',
                      fontSize: 15.5,
                      height: 1.65,
                      color: Color(0xFF2D3142),
                    ),
                  ),
                );
              }),

              const SizedBox(height: 16),

              // كرت "هل ساعدك المقال؟"
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Was this article helpful?',
                      style: TextStyle(
                        fontFamily: 'Crimson',
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: Color(0xFF2D3142),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _FeedbackButton(
                          icon: Icons.thumb_up_outlined,
                          label: 'Yes',
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Thanks for your feedback!'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 10),
                        _FeedbackButton(
                          icon: Icons.thumb_down_outlined,
                          label: 'No',
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content:
                                    Text("We'll work on improving this."),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeedbackButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _FeedbackButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.black12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: AppColors.iconBlue),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Crimson',
                fontSize: 14,
                color: Color(0xFF2D3142),
              ),
            ),
          ],
        ),
      ),
    );
  }
}