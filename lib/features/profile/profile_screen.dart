import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../ui/app_theme.dart';
import '../../ui/neumorphic_container.dart';
import '../../providers/auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              _buildHeader(context),
              
              const SizedBox(height: 32),
              
              // User Profile Card
              _buildProfileCard(context, authState),
              
              const SizedBox(height: 24),
              
              // Settings Section
              _buildSettingsSection(context),
              
              const SizedBox(height: 24),
              
              // About Section
              _buildAboutSection(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Profile',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ),
            Text(
              'Manage your Timeli experience',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
        IconButton(
          onPressed: () {
            // Settings action
          },
          icon: Icon(
            Icons.settings_outlined,
            color: Colors.grey.shade600,
          ),
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            padding: const EdgeInsets.all(12),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileCard(BuildContext context, AuthState authState) {
    return NeumorphicCard(
      child: Column(
        children: [
          // Avatar and basic info
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlue.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person,
                  size: 30,
                  color: AppTheme.primaryBlue,
                ),
              ),
              
              const SizedBox(width: 16),
              
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      authState.user?.name ?? 'Timeli User',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      authState.user?.email ?? 'user@timeli.app',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              
              IconButton(
                onPressed: () {
                  // Edit profile
                },
                icon: const Icon(Icons.edit_outlined),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.grey.shade100,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Quick stats
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  icon: Icons.public,
                  label: 'Saved Cities',
                  value: '${authState.user?.savedCities.length ?? 3}',
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: Colors.grey.shade300,
              ),
              Expanded(
                child: _buildStatItem(
                  icon: Icons.schedule,
                  label: 'Time Zones',
                  value: '${authState.user?.savedCities.length ?? 3}',
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: Colors.grey.shade300,
              ),
              Expanded(
                child: _buildStatItem(
                  icon: Icons.flight,
                  label: 'Trips',
                  value: '0',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Icon(
          icon,
          size: 20,
          color: AppTheme.primaryBlue,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Settings',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        
        const SizedBox(height: 16),
        
        NeumorphicCard(
          padding: const EdgeInsets.all(0),
          child: Column(
            children: [
              _buildSettingsItem(
                icon: Icons.mic,
                title: 'Voice Assistant',
                subtitle: 'Enable voice commands',
                trailing: Switch(
                  value: true,
                  onChanged: (value) {
                    // Toggle voice assistant
                  },
                ),
              ),
              
              const Divider(height: 1),
              
              _buildSettingsItem(
                icon: Icons.notifications,
                title: 'Notifications',
                subtitle: 'Meeting reminders and alerts',
                trailing: Switch(
                  value: true,
                  onChanged: (value) {
                    // Toggle notifications
                  },
                ),
              ),
              
              const Divider(height: 1),
              
              _buildSettingsItem(
                icon: Icons.access_time,
                title: 'Time Format',
                subtitle: '24-hour format',
                trailing: Switch(
                  value: false,
                  onChanged: (value) {
                    // Toggle time format
                  },
                ),
              ),
              
              const Divider(height: 1),
              
              _buildSettingsItem(
                icon: Icons.language,
                title: 'Default Time Zone',
                subtitle: 'UTC',
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  // Open time zone selector
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAboutSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'About',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        
        const SizedBox(height: 16),
        
        NeumorphicCard(
          padding: const EdgeInsets.all(0),
          child: Column(
            children: [
              _buildSettingsItem(
                icon: Icons.help_outline,
                title: 'Help & Support',
                subtitle: 'Get help with Timeli',
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  // Open help
                },
              ),
              
              const Divider(height: 1),
              
              _buildSettingsItem(
                icon: Icons.privacy_tip_outlined,
                title: 'Privacy Policy',
                subtitle: 'How we protect your data',
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  // Open privacy policy
                },
              ),
              
              const Divider(height: 1),
              
              _buildSettingsItem(
                icon: Icons.info_outline,
                title: 'About Timeli',
                subtitle: 'Version 1.0.0',
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  // Show about dialog
                  _showAboutDialog(context);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppTheme.primaryBlue.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 20,
          color: AppTheme.primaryBlue,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 14,
          color: Colors.grey.shade600,
        ),
      ),
      trailing: trailing,
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('About Timeli'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Timeli - Your Global Time Assistant',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('Version 1.0.0'),
            SizedBox(height: 16),
            Text(
              'Timeli makes global time coordination simple and intuitive with voice AI and beautiful design.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}