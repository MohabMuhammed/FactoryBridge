import 'package:flutter/material.dart';

class HelpArticle {
  final String id;
  final String title;
  final String summary;
  final String content;

  const HelpArticle({
    required this.id,
    required this.title,
    required this.summary,
    required this.content,
  });
}

class HelpCategory {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final List<HelpArticle> articles;

  const HelpCategory({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.articles,
  });
}

// ============ All help articles in one place ============
// If you want to add or edit an article, modify it here only

final List<HelpCategory> kHelpCategories = [
  HelpCategory(
    id: 'getting_started',
    title: 'Getting started',
    description: 'Learn the basics of using FactoryBridge',
    icon: Icons.menu_book_rounded,
    articles: const [
      HelpArticle(
        id: 'gs_1',
        title: 'Welcome to FactoryBridge',
        summary: 'A quick overview of what FactoryBridge does.',
        content:
            'FactoryBridge is a platform that connects fashion brands with verified manufacturing factories. Whether you are a small designer launching your first collection or an established brand scaling production, you will find the right manufacturing partner here.\n\nOn FactoryBridge you can browse factories by category, location, and minimum order quantity, post production requests, communicate directly with factory owners, and manage your orders end-to-end inside the app.\n\nIf you are a factory, you can showcase your capabilities, receive order requests from verified brands, and grow your business with new clients.',
      ),
      HelpArticle(
        id: 'gs_2',
        title: 'Creating your account',
        summary: 'Sign up as a brand or as a factory.',
        content:
            'When you open FactoryBridge for the first time, you will be asked to choose your role: Brand or Factory.\n\nAs a Brand, you create an account using your business email, then complete your profile with your brand name, the categories you work in, and your location.\n\nAs a Factory, you sign up with your business details, then add information about your specialties, production capacity, equipment, and minimum order quantity.\n\nVerification usually takes 24 to 48 hours. Once verified, you can start using all features.',
      ),
      HelpArticle(
        id: 'gs_3',
        title: 'Finding the right factory',
        summary: 'Tips for choosing a manufacturing partner.',
        content:
            'Start with the Search page and use filters to narrow down factories by category (knitwear, denim, formalwear, etc.), country, and minimum order quantity.\n\nLook at each factory profile carefully: review their portfolio, certifications, lead times, and customer reviews. Bookmark factories that look promising.\n\nBefore committing, reach out to 2 or 3 factories through the in-app chat. Ask about samples, pricing, and timelines. A good factory will respond clearly and promptly.\n\nTrust the platform reviews but also trust your instinct. Communication quality early on is a strong signal of how the partnership will go.',
      ),
      HelpArticle(
        id: 'gs_4',
        title: 'Navigating the app',
        summary: 'Quick tour of the main screens.',
        content:
            'The Home screen shows recommended factories and recent activity. Use the bottom navigation to switch between Home, Search, Orders, Messages, and Profile.\n\nThe Search tab lets you find factories by keyword or filters. The Orders tab tracks all your active and completed orders. Messages keeps your conversations with factories and support in one place.\n\nThe Profile tab is where you manage your account, notifications, payment methods, and access the Help Center.',
      ),
    ],
  ),
  HelpCategory(
    id: 'account',
    title: 'Account management',
    description: 'Learn how to manage your account',
    icon: Icons.person_outline_rounded,
    articles: const [
      HelpArticle(
        id: 'ac_1',
        title: 'Editing your profile',
        summary: 'Update your name, photo, and business info.',
        content:
            'Go to the Profile tab and tap the edit icon next to your name. You can update your display name, profile picture, business description, and contact information at any time.\n\nKeep your profile up to date — factories and brands are more likely to engage with profiles that look complete and active. A clear profile picture and a short bio describing your brand or factory go a long way.',
      ),
      HelpArticle(
        id: 'ac_2',
        title: 'Changing your password',
        summary: 'Keep your account secure.',
        content:
            'Open the Profile tab, then go to Settings → Security → Change Password. You will need to enter your current password before setting a new one.\n\nFor your safety, choose a password that is at least 8 characters long, mixing letters, numbers, and symbols. Avoid reusing passwords from other apps.\n\nIf you forgot your password, tap "Forgot Password" on the login screen and we will email you a reset link.',
      ),
      HelpArticle(
        id: 'ac_3',
        title: 'Notification preferences',
        summary: 'Control what you get notified about.',
        content:
            'You can fine-tune notifications from Profile → Settings → Notifications. Toggle alerts for new messages, order updates, factory replies, and platform announcements.\n\nWe recommend keeping order and message notifications on so you do not miss time-sensitive updates from factories. Marketing notifications can be turned off without affecting your account.',
      ),
      HelpArticle(
        id: 'ac_4',
        title: 'Deleting your account',
        summary: 'How to permanently remove your account.',
        content:
            'If you want to delete your account, go to Profile → Settings → Account → Delete Account. You will be asked to confirm and provide a reason (optional but helpful for us).\n\nAccount deletion is permanent. All your orders, messages, and profile data will be removed after 30 days. Active orders must be completed or cancelled before deletion.\n\nIf you just want a break, you can deactivate your account instead — your profile will be hidden but your data is preserved if you come back.',
      ),
    ],
  ),
  HelpCategory(
    id: 'orders',
    title: 'Orders & Production',
    description: 'Everything about placing and tracking orders',
    icon: Icons.inventory_2_outlined,
    articles: const [
      HelpArticle(
        id: 'or_1',
        title: 'Placing your first order',
        summary: 'Step-by-step guide for brands.',
        content:
            'Once you have chosen a factory, tap "Request Quote" on their profile. Fill in the order details: product type, quantity, materials, sizes, and your target delivery date. You can also attach reference images or tech packs.\n\nThe factory will review your request and reply with a quotation. You can negotiate price, quantity, and timelines through the chat before confirming. Once both sides agree, the order moves to production.',
      ),
      HelpArticle(
        id: 'or_2',
        title: 'Tracking your order',
        summary: 'Stay updated on production progress.',
        content:
            'Every order has a status: Pending, In Production, Quality Check, Shipped, and Delivered. You can view the current stage from the Orders tab.\n\nFactories update the status as work progresses and often share photos during production. You will receive a notification at every stage change. If something is unclear, message the factory directly from the order page.',
      ),
      HelpArticle(
        id: 'or_3',
        title: 'Quality and samples',
        summary: 'How to ensure your product meets expectations.',
        content:
            'Always request a sample before committing to a full production run. Most factories on FactoryBridge offer paid samples; the cost is often deducted from the final order.\n\nWhen the sample arrives, check fabric, stitching, fit, and finishing carefully. If anything is off, send feedback to the factory through the order chat. A clear, written list of changes works better than verbal feedback.',
      ),
      HelpArticle(
        id: 'or_4',
        title: 'Cancelling an order',
        summary: 'When and how cancellations are allowed.',
        content:
            'You can cancel an order from the order page as long as production has not started. Once production begins, cancellation depends on the factory\'s policy and any costs already incurred.\n\nIf you need to cancel mid-production, contact the factory first to discuss options. Most factories are willing to find a compromise for serious issues. If the conversation stalls, you can escalate to FactoryBridge support.',
      ),
    ],
  ),
  HelpCategory(
    id: 'payments',
    title: 'Payments & Billing',
    description: 'Payments, invoices, and refunds',
    icon: Icons.payment_outlined,
    articles: const [
      HelpArticle(
        id: 'pm_1',
        title: 'Payment methods',
        summary: 'How payments work on FactoryBridge.',
        content:
            'FactoryBridge supports bank transfers, credit/debit cards, and select digital wallets. The available methods depend on your country and the factory\'s preferences.\n\nFor large orders, factories typically request a deposit (30–50%) before starting production, with the balance due before shipping. The full schedule is set during the quotation step.',
      ),
      HelpArticle(
        id: 'pm_2',
        title: 'Reading your invoice',
        summary: 'Understanding charges and fees.',
        content:
            'Every order generates an invoice you can download from the order page. It lists the unit price, quantity, materials, shipping, and any applicable platform or processing fees.\n\nIf any line item is unclear, message the factory or contact support. We always recommend reviewing the invoice before payment.',
      ),
      HelpArticle(
        id: 'pm_3',
        title: 'Refunds',
        summary: 'When and how refunds are issued.',
        content:
            'Refunds are handled case by case and depend on the order stage. If production has not started, full refunds are usually possible.\n\nIf the issue is with product quality or delivery, open a dispute from the order page within 14 days of delivery. Our support team will mediate between you and the factory to reach a fair resolution.',
      ),
    ],
  ),
];
