import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'ui/app_theme.dart';
import 'services/local_storage.dart';
import 'services/api_service.dart';
import 'services/notification_service.dart';
import 'features/core/assistant_service.dart';
import 'features/core/auth_repo.dart';
import 'features/pulse/pulse_screen.dart';
import 'features/profile/profile_screen.dart';
import 'features/golden_window/golden_window_screen.dart';
import 'features/jet_lag/jet_lag_screen.dart';
import 'features/contacts/contacts_screen.dart';
import 'features/team/team_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize timezone data
  tz.initializeTimeZones();
  
  // Initialize services
  await _initializeServices();
  
  runApp(
    const ProviderScope(
      child: TimeliApp(),
    ),
  );
}

Future<void> _initializeServices() async {
  // Initialize local storage
  final storageService = LocalStorageService();
  await storageService.initialize();
  
  // Initialize auth repository
  AuthRepository().initialize();
  
  // Initialize API service
  ApiService().initialize();
  
  // Initialize assistant service
  await AssistantService().initialize();
  
  // Initialize notification service
  await NotificationService().initialize();
}

class TimeliApp extends StatelessWidget {
  const TimeliApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Timeli - Your Global Time Assistant',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: const TimeliHome(),
    );
  }
}

class TimeliHome extends ConsumerStatefulWidget {
  const TimeliHome({super.key});

  @override
  ConsumerState<TimeliHome> createState() => _TimeliHomeState();
}

class _TimeliHomeState extends ConsumerState<TimeliHome> {
  int _currentIndex = 0;
  
  final List<Widget> _screens = [
    const PulseScreen(), // Zone 1: The Global Clock & The Pulse
    const GoldenWindowScreen(), // Zone 2: The Golden Window
    const ContactsScreen(), // Contacts with time zones
    const TeamScreen(), // Team collaboration
    const JetLagScreen(), // Zone 3: Jet-Lag Genius
    const ProfileScreen(), // Zone 4: User Profile & Settings
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: _buildBottomNavigation(),
      floatingActionButton: _buildVoiceButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _buildBottomNavigation() {
    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 8.0,
      color: Colors.white,
      elevation: 8,
      child: SizedBox(
        height: 60,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(
              icon: Icons.public,
              label: 'Pulse',
              index: 0,
            ),
            _buildNavItem(
              icon: Icons.schedule,
              label: 'Schedule',
              index: 1,
            ),
            _buildNavItem(
              icon: Icons.contacts,
              label: 'Contacts',
              index: 2,
            ),
            const SizedBox(width: 40), // Space for FAB
            _buildNavItem(
              icon: Icons.groups,
              label: 'Teams',
              index: 3,
            ),
            _buildNavItem(
              icon: Icons.flight,
              label: 'Travel',
              index: 4,
            ),
            _buildNavItem(
              icon: Icons.person,
              label: 'Profile',
              index: 5,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
  }) {
    final isSelected = _currentIndex == index;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isSelected ? AppTheme.primaryBlue : Colors.grey.shade600,
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isSelected ? AppTheme.primaryBlue : Colors.grey.shade600,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVoiceButton() {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryBlue,
            AppTheme.secondaryBlue,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryBlue.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(32),
          onTap: _handleVoiceInput,
          onLongPress: _showVoiceInfo,
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Icon(
                Icons.mic,
                color: Colors.white,
                size: 28,
              ),
              Positioned(
                bottom: 8,
                right: 8,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showVoiceInfo() {
    final assistant = AssistantService();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Voice Assistant'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(assistant.canListen
                ? '🎤 Microphone: Active'
                : '🎤 Microphone: Not available'),
            const SizedBox(height: 8),
            const Text('🔊 Text-to-Speech: Active'),
            const SizedBox(height: 12),
            const Text(
              'Tap the voice button and speak a command. Timeli will listen, understand, and reply out loud.',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  void _handleVoiceInput() async {
    final assistant = AssistantService();

    // Try to initialize if not already done
    if (!assistant.isInitialized) {
      final initialized = await assistant.initialize();
      if (!mounted) return;
      if (!initialized) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Voice features are not available on this device.'),
            duration: Duration(seconds: 3),
          ),
        );
        return;
      }
    }

    // Check if we can actually listen (microphone available)
    if (!assistant.canListen) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Microphone access is required for voice commands. Please enable it in your device settings.',
          ),
          duration: Duration(seconds: 4),
        ),
      );
      return;
    }

    // Show listening indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const VoiceListeningDialog(),
    );

    await assistant.startListening(
      onResult: (result) {
        Navigator.pop(context); // Close listening dialog
        _processVoiceCommand(result);
      },
      onError: (error) {
        Navigator.pop(context); // Close listening dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Voice error: $error')),
        );
      },
    );
  }

  void _processVoiceCommand(String command) {
    final assistant = AssistantService();
    final response = assistant.processVoiceCommand(command);

    // Speak the response
    assistant.speak(response);

    // Show response in a snackbar
    _showVoiceResponse(response);
  }

  void _showVoiceResponse(String response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.volume_up, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(response)),
          ],
        ),
        duration: const Duration(seconds: 5),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Stop',
          onPressed: () {
            // Stop TTS if needed
          },
        ),
      ),
    );
  }
}

// Placeholder widgets for other features
class GoldenWindowPlaceholder extends StatelessWidget {
  const GoldenWindowPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.schedule, size: 64, color: AppTheme.primaryBlue),
            SizedBox(height: 16),
            Text(
              'Golden Window',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Coming Soon',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

class JetLagPlaceholder extends StatelessWidget {
  const JetLagPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.flight, size: 64, color: AppTheme.primaryBlue),
            SizedBox(height: 16),
            Text(
              'Jet-Lag Genius',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Coming Soon',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

class VoiceListeningDialog extends StatelessWidget {
  const VoiceListeningDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.mic,
                color: AppTheme.primaryBlue,
                size: 40,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Listening...',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Speak your command',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
