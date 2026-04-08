import 'package:iunu/core/theme/app_colors.dart';
import 'package:iunu/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({Key? key}) : super(key: key);

  final List<FAQItem> _faqs = const [
    FAQItem(
      question: 'How do I place an order?',
      answer:
          'Browse products, add items to your cart, proceed to checkout, select delivery address and payment method, then confirm your order.',
    ),
    FAQItem(
      question: 'What payment methods are accepted?',
      answer:
          'We accept credit/debit cards, digital wallets, and cash on delivery for your convenience.',
    ),
    FAQItem(
      question: 'How can I track my order?',
      answer:
          'Go to "My Orders" section, select your order, and click "Track Order" to see real-time delivery status.',
    ),
    FAQItem(
      question: 'What is the return policy?',
      answer:
          'You can return products within 7 days of delivery if they are unused and in original packaging. Contact support to initiate a return.',
    ),
    FAQItem(
      question: 'How do I cancel an order?',
      answer:
          'You can cancel orders that are in "Pending" or "Confirmed" status from the order details page.',
    ),
    FAQItem(
      question: 'How long does delivery take?',
      answer:
          'Standard delivery takes 3-5 business days. Express delivery is available for select products and locations.',
    ),
    FAQItem(
      question: 'How do I add items to my wishlist?',
      answer:
          'Click the heart icon on any product to add it to your wishlist for easy access later.',
    ),
    FAQItem(
      question: 'Can I change my delivery address?',
      answer:
          'You can change the delivery address before the order is shipped. Go to order details and contact support.',
    ),
    FAQItem(
      question: 'How do I contact customer support?',
      answer:
          'You can reach us through the "Contact Us" page, email, or phone. Our support team is available 24/7.',
    ),
    FAQItem(
      question: 'Is my payment information secure?',
      answer:
          'Yes, we use industry-standard encryption to protect your payment information and personal data.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppColors.background
          : AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Text(
          'Help & FAQ',
          style: AppTextStyles.h3.copyWith(color: Colors.white),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.help_outline, color: AppColors.primary, size: 32),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    'Frequently Asked Questions',
                    style: AppTextStyles.h3.copyWith(color: AppColors.primary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // FAQ Items
          ..._faqs.map((faq) => _buildFAQItem(context, faq)),

          const SizedBox(height: 24),

          // Still Need Help
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.surface
                  : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.border
                    : AppColors.borderLight,
              ),
            ),
            child: Column(
              children: [
                Icon(Icons.support_agent, color: AppColors.primary, size: 48),
                const SizedBox(height: 16),
                Text('Still need help?', style: AppTextStyles.h3),
                const SizedBox(height: 8),
                Text(
                  'Our support team is here to assist you',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    // Navigate to contact screen
                  },
                  icon: const Icon(Icons.contact_support),
                  label: const Text('Contact Support'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFAQItem(BuildContext context, FAQItem faq) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.surface
            : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.border
              : AppColors.borderLight,
        ),
      ),
      child: Theme(
        data: ThemeData(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          title: Text(
            faq.question,
            style: AppTextStyles.bodyLarge.copyWith(
              fontWeight: FontWeight.w600,
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.textPrimary
                  : AppColors.textPrimaryLight,
            ),
          ),
          children: [
            Text(
              faq.answer,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FAQItem {
  final String question;
  final String answer;

  const FAQItem({required this.question, required this.answer});
}
