import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_forge/providers/storage_provider.dart';
import 'package:habit_forge/screens/main_screen.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  final TextEditingController _nameController = TextEditingController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentPage = index;
    });
  }

  Future<void> _completeOnboarding() async {
    final localStorageService = ref.read(localStorageServiceProvider);
    await localStorageService.setUserName(_nameController.text.trim());
    await localStorageService.setOnboardingCompleted(true);

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const MainScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            PageView(
              controller: _pageController,
              onPageChanged: _onPageChanged,
              children: [
                _buildPage(
                  context,
                  color: Colors.blue.shade100,
                  icon: Icons.track_changes,
                  title: 'Welcome to Habit Forge!',
                  description:
                      'Your personal companion for building lasting habits and achieving your goals.',
                ),
                _buildPage(
                  context,
                  color: Colors.green.shade100,
                  icon: Icons.offline_bolt,
                  title: 'Offline & Private',
                  description:
                      'All your data stays on your device. No sign-ups, no cloud sync, just pure focus on your habits.',
                ),
                _buildPage(
                  context,
                  color: Colors.orange.shade100,
                  icon: Icons.check_circle_outline,
                  title: 'Track & Progress',
                  description:
                      'Easily track daily habits, monitor your progress, and celebrate your streaks!',
                ),
                _buildNameInputPage(context),
              ],
            ),
            Positioned(
              bottom: 32,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (index) => _buildDot(index)),
              ),
            ),
            Positioned(
              bottom: 32,
              right: 20,
              child: _currentPage == 3
                  ? ElevatedButton(
                      onPressed: _nameController.text.trim().isEmpty
                          ? null
                          : _completeOnboarding,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: const Text('Get Started'),
                    )
                  : TextButton(
                      onPressed: () {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeIn,
                        );
                      },
                      child: const Text(
                        'Next',
                        style: TextStyle(color: Colors.teal, fontSize: 16),
                      ),
                    ),
            ),
            if (_currentPage != 3)
              Positioned(
                bottom: 32,
                left: 20,
                child: TextButton(
                  onPressed: () {
                    _pageController.jumpToPage(3); // Skip to name input
                  },
                  child: const Text(
                    'Skip',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(
    BuildContext context, {
    required Color color,
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      color: color,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 100, color: Colors.teal.shade700),
          const SizedBox(height: 40),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.teal.shade900,
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40.0),
            child: Text(
              description,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: Colors.teal.shade800),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNameInputPage(BuildContext context) {
    return Container(
      color: Colors.purple.shade100,
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.person_outline,
              size: 100,
              color: Colors.deepPurple.shade700,
            ),
            const SizedBox(height: 40),
            Text(
              'What should we call you?',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple.shade900,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Your Name',
                hintText: 'e.g., Alex',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white.withAlpha((255 * 0.8).round()),
              ),
              onChanged: (text) {
                setState(() {
                  // Rebuild to enable/disable button
                });
              },
            ),
            const SizedBox(height: 20),
            Text(
              "We'll use this to greet you. Your data stays private on your device.",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.deepPurple.shade800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDot(int index) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      margin: const EdgeInsets.symmetric(horizontal: 4.0),
      height: 10.0,
      width: _currentPage == index ? 24.0 : 10.0,
      decoration: BoxDecoration(
        color: _currentPage == index ? Colors.teal : Colors.grey,
        borderRadius: BorderRadius.circular(5),
      ),
    );
  }
}
