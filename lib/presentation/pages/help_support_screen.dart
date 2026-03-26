import 'package:flutter/material.dart';
import 'package:hotel_reservation_app/core/constants/app_colors.dart';
import 'package:hotel_reservation_app/core/constants/app_dimensions.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  late TextEditingController _messageController;

  @override
  void initState() {
    super.initState();
    _messageController = TextEditingController();
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _submitFeedback() {
    if (_messageController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please type a message')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Thank you! Your message has been sent to our support team.'),
        backgroundColor: AppColors.success,
      ),
    );

    _messageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help & Support'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.paddingLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Frequently Asked Questions',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppDimensions.paddingMd),
            _buildFAQItem(
              context,
              'How do I cancel a booking?',
              'You can cancel pending bookings from the Bookings tab. Click the Cancel button and provide a reason. Refunds are processed based on the cancellation policy.',
            ),
            const SizedBox(height: AppDimensions.paddingMd),
            _buildFAQItem(
              context,
              'What is the refund policy?',
              'Refunds are calculated based on days until check-in: 3+ days (100%), 1-2 days (70%), same day (50%), or no refund after check-in.',
            ),
            const SizedBox(height: AppDimensions.paddingMd),
            _buildFAQItem(
              context,
              'How long does admin approval take?',
              'Most bookings are reviewed within 1-2 hours. You will receive a notification once your booking is confirmed or requires more information.',
            ),
            const SizedBox(height: AppDimensions.paddingMd),
            _buildFAQItem(
              context,
              'Can I modify my booking dates?',
              'Contact our support team for date modifications. Cancel your current booking and create a new one if the dates are blocked.',
            ),
            const SizedBox(height: AppDimensions.paddingXl),
            Text(
              'Contact Support',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppDimensions.paddingMd),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppDimensions.paddingMd),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.email, color: AppColors.primary),
                      title: const Text('Email'),
                      subtitle: const Text('luxestay@gmail.com'),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Email copied to clipboard'),
                          ),
                        );
                      },
                    ),
                    const Divider(color: AppColors.neutral300),
                    ListTile(
                      leading: const Icon(Icons.phone, color: AppColors.primary),
                      title: const Text('Phone'),
                      subtitle: const Text('+63 999 510 674'),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Phone number copied to clipboard'),
                          ),
                        );
                      },
                    ),
                    const Divider(color: AppColors.neutral300),
                    ListTile(
                      leading: const Icon(Icons.access_time,
                          color: AppColors.primary),
                      title: const Text('Support Hours'),
                      subtitle: const Text('Monday - Sunday, 8 AM - 10 PM'),
                      onTap: () {},
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.paddingXl),
            Text(
              'Send us a Message',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppDimensions.paddingMd),
            TextField(
              controller: _messageController,
              decoration: InputDecoration(
                hintText: 'Describe your issue or ask a question...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.all(AppDimensions.paddingMd),
              ),
              maxLines: 5,
              maxLength: 1000,
            ),
            const SizedBox(height: AppDimensions.paddingMd),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submitFeedback,
                child: const Text('Send Message'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFAQItem(
    BuildContext context,
    String question,
    String answer,
  ) {
    return Card(
      child: ExpansionTile(
        title: Text(
          question,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(AppDimensions.paddingMd),
            child: Text(
              answer,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
