import 'package:flutter/material.dart';
import 'constants/colors.dart';

class LegalScreen extends StatelessWidget {
  static const routeName = '/legal';

  const LegalScreen({super.key});

  Widget _buildFormattedContent(String content) {
    final lines = content.split('\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: lines.map((line) {
        final isHeading = RegExp(r'^\d+\.').hasMatch(line.trim());
        final isDate = line.trim().startsWith('Last updated');
        return Padding(
          padding: EdgeInsets.only(bottom: isHeading ? 6 : 10),
          child: Text(
            line,
            style: TextStyle(
              fontFamily: 'Crimson',
              fontSize: isHeading ? 16 : 14,
              fontWeight: isHeading ? FontWeight.w700 : FontWeight.normal,
              color: isDate
                  ? const Color(0x99081B36)
                  : const Color(0xFF081B36),
              height: 1.6,
            ),
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, String>;
    final title = args['title'] ?? '';
    final content = args['content'] ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFFF0E8DE),
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        title: Text(
          title,
          style: const TextStyle(
            fontFamily: 'Crimson',
            fontWeight: FontWeight.w700,
            fontSize: 20,
            color: AppColors.accentBeige,
          ),
        ),
        iconTheme: const IconThemeData(color: AppColors.accentBeige),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFFBF7F2),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0x33E8D8C4), width: 1.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0x12081B36),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: _buildFormattedContent(content),
        ),
      ),
    );
  }
}