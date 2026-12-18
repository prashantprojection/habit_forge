import 'package:material_ui/material_ui.dart';
import 'package:habit_forge/utils/app_colors.dart';
import 'package:url_launcher/url_launcher.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  Future<void> _sendEmail() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: 'support@habitforge.com',
      query: 'subject=Habit Forge Support Request',
    );

    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: AppColors.getBackgroundGradient(context),
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back),
                      color: AppColors.darkBrown,
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.cardSurface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      'Help & Support',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkBrown,
                          ),
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  children: [
                    // FAQs Section
                    Text(
                      'Frequently Asked Questions',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkBrown,
                      ),
                    ),
                    const SizedBox(height: 16),

                    _FaqCard(
                      question: 'How do I create a new habit?',
                      answer:
                          'Tap the + button on the main screen to create a new habit. Fill in the name, choose an icon, and set your desired frequency.',
                    ),

                    _FaqCard(
                      question: 'How do I set reminders for my habits?',
                      answer:
                          'Go to More > Reminders, select a habit, and set the time you want to be reminded. Make sure notifications are enabled.',
                    ),

                    _FaqCard(
                      question: 'How are streaks calculated?',
                      answer:
                          'Streaks count consecutive days where you complete your habit. Missing a day resets the streak to 0.',
                    ),

                    _FaqCard(
                      question: 'Can I edit or delete a habit?',
                      answer:
                          'Yes! Long press on a habit card or tap the edit button to modify it. You can also delete habits from the edit screen.',
                    ),

                    _FaqCard(
                      question: 'What are the different themes?',
                      answer:
                          'Habit Forge offers three themes: Classic (warm pastels), Aurora (vibrant gradients), and Minimal (clean and simple). Change themes in the More screen.',
                    ),

                    const SizedBox(height: 32),

                    // Contact Support
                    Text(
                      'Need More Help?',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkBrown,
                      ),
                    ),
                    const SizedBox(height: 16),

                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.cardSurface,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.darkBrown.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.mail_outline,
                            size: 48,
                            color: AppColors.pastelPeach,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Contact Support',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.darkBrown,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Have a question or issue? We\'re here to help!',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: AppColors.mediumBrown),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _sendEmail,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.darkBrown,
                              foregroundColor: AppColors.creamBackground,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 32,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('Email Support'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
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

class _FaqCard extends StatefulWidget {
  final String question;
  final String answer;

  const _FaqCard({required this.question, required this.answer});

  @override
  State<_FaqCard> createState() => _FaqCardState();
}

class _FaqCardState extends State<_FaqCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkBrown.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: ExpansionTile(
          title: Text(
            widget.question,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.darkBrown,
            ),
          ),
          trailing: Icon(
            _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
            color: AppColors.darkBrown,
          ),
          backgroundColor: AppColors.cardSurface,
          collapsedBackgroundColor: AppColors.cardSurface,
          onExpansionChanged: (expanded) {
            setState(() {
              _isExpanded = expanded;
            });
          },
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(
                widget.answer,
                style: TextStyle(color: AppColors.mediumBrown, height: 1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
