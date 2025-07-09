import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_animations/simple_animations.dart';
import '../app_state.dart';
import 'goals_screen.dart';
import 'rewards_screen.dart';
import 'settings_screen.dart';

// **NEW**: Converted to a StatefulWidget
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  @override
  void initState() {
    super.initState();
    // Use WidgetsBinding to wait for the build to complete before showing the modal
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndShowOnboarding();
    });
  }

  // **NEW**: Logic to check if onboarding has been seen
  Future<void> _checkAndShowOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    final hasSeenOnboarding =
        prefs.getBool(AppState.keyHasSeenOnboarding) ?? false;

    if (!hasSeenOnboarding && mounted) {
      _showOnboardingSheet();
    }
  }

  // **NEW**: Method to show the onboarding bottom sheet
  void _showOnboardingSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => const OnboardingFlow(),
    ).whenComplete(() async {
      // Set the flag after the sheet is dismissed
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(AppState.keyHasSeenOnboarding, true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Motivation Coin'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, size: 28),
            tooltip: 'Settings',
            onPressed: appState.isLoading
                ? null
                : () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const SettingsScreen()),
                    );
                  },
          ),
          IconButton(
            icon: const Icon(Icons.star_outline_rounded, size: 30),
            tooltip: 'View Rewards',
            onPressed: appState.isLoading
                ? null
                : () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const RewardsScreen()),
                    );
                  },
          ),
          IconButton(
            icon: const Icon(Icons.flag_circle_outlined, size: 30),
            tooltip: 'Achieve a Goal',
            onPressed: appState.isLoading
                ? null
                : () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const GoalsScreen()),
                    );
                  },
          ),
        ],
      ),
      body: appState.isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    'Loading your progress...',
                    style: TextStyle(fontSize: 16, color: Colors.white70),
                  ),
                ],
              ),
            )
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const Text(
                    'Total Score:',
                    style: TextStyle(fontSize: 24, color: Colors.white70),
                  ),
                  Text(
                    '${appState.totalScore}',
                    style: const TextStyle(
                        fontSize: 72, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 40),
                  CoinAnimation(
                    isFlipping: appState.coinIsFlipping,
                    pointsToAdd: appState.pointsFromLastAttempt,
                  ),
                  const SizedBox(height: 20),
                  if (appState.lastFlipResult != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Text(
                        appState.lastFlipResult!,
                        style: const TextStyle(
                            fontSize: 22,
                            color: Colors.amber,
                            fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  const Spacer(),
                  const Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Text(
                      'Tap the flag icon to achieve a goal and try your luck!',
                      style: TextStyle(
                          fontSize: 16,
                          fontStyle: FontStyle.italic,
                          color: Colors.white70),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class CoinAnimation extends StatelessWidget {
  final bool isFlipping;
  final int pointsToAdd;

  const CoinAnimation(
      {required this.isFlipping, required this.pointsToAdd, super.key});

  @override
  Widget build(BuildContext context) {
    return PlayAnimationBuilder<double>(
      key: UniqueKey(),
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 800),
      builder: (context, value, child) {
        final rotationY = value * 3 * 3.1415;
        final opacity = isFlipping ? 1.0 : 0.0;
        final verticalOffset =
            isFlipping ? Curves.easeOut.transform(value) * -70 : 0.0;

        return Opacity(
          opacity: opacity,
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(rotationY)
              ..translate(0.0, verticalOffset, 0.0),
            child: child,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.amber,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              spreadRadius: 2,
              blurRadius: 10,
            )
          ],
        ),
        child: Text(
          '+$pointsToAdd',
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
    );
  }
}

// **NEW**: The widget for the onboarding flow
class OnboardingFlow extends StatelessWidget {
  const OnboardingFlow({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.emoji_objects_outlined,
              size: 60, color: Colors.amber),
          const SizedBox(height: 20),
          const Text(
            'Welcome to Motivation Coin!',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          const _OnboardingStep(
            icon: Icons.flag_circle_outlined,
            title: '1. Set Your Goals',
            description: 'Define tasks you want to accomplish.',
          ),
          const SizedBox(height: 20),
          const _OnboardingStep(
            icon: Icons.casino_outlined,
            title: '2. Flip for Points',
            description:
                'Achieve a goal to flip a coin for a chance to win points.',
          ),
          const SizedBox(height: 20),
          const _OnboardingStep(
            icon: Icons.star_outline_rounded,
            title: '3. Claim Rewards',
            description:
                'Use your points to claim real-life rewards you set for yourself.',
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Let's Go!"),
          ),
        ],
      ),
    );
  }
}

class _OnboardingStep extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  const _OnboardingStep(
      {required this.icon, required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 30, color: Colors.tealAccent),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(description, style: TextStyle(color: Colors.white70)),
            ],
          ),
        ),
      ],
    );
  }
}
