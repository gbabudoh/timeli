import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../ui/app_theme.dart';
import '../../ui/neumorphic_container.dart';
import 'contact_model.dart';
import 'contact_service.dart';
import 'add_contact_dialog.dart';

class ContactsScreen extends ConsumerStatefulWidget {
  const ContactsScreen({super.key});

  @override
  ConsumerState<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends ConsumerState<ContactsScreen> {
  final _contactService = ContactService();
  List<TimeZoneContact> _contacts = [];
  String _searchQuery = '';
  bool _showFavoritesOnly = false;

  @override
  void initState() {
    super.initState();
    _loadSampleContacts();
  }

  void _loadSampleContacts() {
    // Sample contacts for demo
    setState(() {
      _contacts = [
        TimeZoneContact()
          ..id = '1'
          ..name = 'Sarah Chen'
          ..email = 'sarah@company.com'
          ..timeZone = 'Asia/Tokyo'
          ..city = 'Tokyo'
          ..country = 'Japan'
          ..isFavorite = true
          ..tags = ['Work', 'Engineering'],
        TimeZoneContact()
          ..id = '2'
          ..name = 'James Wilson'
          ..email = 'james@startup.io'
          ..timeZone = 'America/New_York'
          ..city = 'New York'
          ..country = 'USA'
          ..isFavorite = true
          ..tags = ['Client'],
        TimeZoneContact()
          ..id = '3'
          ..name = 'Emma Schmidt'
          ..email = 'emma@design.de'
          ..timeZone = 'Europe/Berlin'
          ..city = 'Berlin'
          ..country = 'Germany'
          ..tags = ['Design', 'Freelance'],
        TimeZoneContact()
          ..id = '4'
          ..name = 'Raj Patel'
          ..email = 'raj@tech.in'
          ..timeZone = 'Asia/Mumbai'
          ..city = 'Mumbai'
          ..country = 'India'
          ..tags = ['Work', 'Backend'],
        TimeZoneContact()
          ..id = '5'
          ..name = 'Maria Santos'
          ..email = 'maria@agency.br'
          ..timeZone = 'America/Sao_Paulo'
          ..city = 'São Paulo'
          ..country = 'Brazil'
          ..tags = ['Marketing'],
      ];
    });
  }

  List<TimeZoneContact> get _filteredContacts {
    var contacts = _contacts;
    
    if (_showFavoritesOnly) {
      contacts = contacts.where((c) => c.isFavorite).toList();
    }
    
    if (_searchQuery.isNotEmpty) {
      contacts = contacts.where((c) =>
        c.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        c.city.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        c.tags.any((t) => t.toLowerCase().contains(_searchQuery.toLowerCase()))
      ).toList();
    }
    
    return contacts;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSearchBar(),
            _buildFilterChips(),
            Expanded(child: _buildContactsList()),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddContactDialog,
        backgroundColor: AppTheme.primaryBlue,
        child: const Icon(Icons.person_add, color: Colors.white),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Contacts',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
              Text(
                '${_contacts.length} people across time zones',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
          IconButton(
            onPressed: () {
              // Import contacts
            },
            icon: const Icon(Icons.upload_file),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              padding: const EdgeInsets.all(12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: TextField(
        onChanged: (value) => setState(() => _searchQuery = value),
        decoration: InputDecoration(
          hintText: 'Search contacts, cities, or tags...',
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          FilterChip(
            label: const Text('All'),
            selected: !_showFavoritesOnly,
            onSelected: (selected) => setState(() => _showFavoritesOnly = false),
            selectedColor: AppTheme.primaryBlue.withValues(alpha: 0.2),
          ),
          const SizedBox(width: 8),
          FilterChip(
            label: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.star, size: 16),
                SizedBox(width: 4),
                Text('Favorites'),
              ],
            ),
            selected: _showFavoritesOnly,
            onSelected: (selected) => setState(() => _showFavoritesOnly = selected),
            selectedColor: Colors.amber.withValues(alpha: 0.2),
          ),
        ],
      ),
    );
  }

  Widget _buildContactsList() {
    final contacts = _filteredContacts;
    
    if (contacts.isEmpty) {
      return _buildEmptyState();
    }

    // Group by availability
    final available = <TimeZoneContact>[];
    final unavailable = <TimeZoneContact>[];
    
    for (final contact in contacts) {
      final availability = _contactService.checkAvailability(contact);
      if (availability.isAvailable) {
        available.add(contact);
      } else {
        unavailable.add(contact);
      }
    }

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        if (available.isNotEmpty) ...[
          _buildSectionHeader('Available Now', Icons.check_circle, Colors.green),
          ...available.map((c) => _buildContactCard(c)),
          const SizedBox(height: 16),
        ],
        if (unavailable.isNotEmpty) ...[
          _buildSectionHeader('Not Available', Icons.schedule, Colors.grey),
          ...unavailable.map((c) => _buildContactCard(c)),
        ],
        const SizedBox(height: 80), // Space for FAB
      ],
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactCard(TimeZoneContact contact) {
    final availability = _contactService.checkAvailability(contact);
    final localTime = _contactService.getFormattedLocalTime(contact);
    final timeDiff = _contactService.getTimeDifference(contact);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: NeumorphicCard(
        child: InkWell(
          onTap: () => _showContactDetails(contact),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Avatar
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: _getAvatarColor(contact.name),
                      child: Text(
                        contact.name.substring(0, 1).toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: availability.isAvailable ? Colors.green : Colors.grey,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(width: 16),
                
                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            contact.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (contact.isFavorite) ...[
                            const SizedBox(width: 4),
                            const Icon(Icons.star, size: 16, color: Colors.amber),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${contact.city}, ${contact.country}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        availability.statusMessage,
                        style: TextStyle(
                          fontSize: 12,
                          color: availability.isAvailable ? Colors.green : Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Time
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      localTime,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      timeDiff,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people_outline,
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'No contacts found',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add contacts to see their availability',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Color _getAvatarColor(String name) {
    final colors = [
      Colors.blue,
      Colors.purple,
      Colors.teal,
      Colors.orange,
      Colors.pink,
      Colors.indigo,
    ];
    return colors[name.hashCode % colors.length];
  }

  void _showAddContactDialog() {
    showDialog(
      context: context,
      builder: (context) => AddContactDialog(
        onContactAdded: (contact) {
          setState(() {
            _contacts.add(contact);
          });
        },
      ),
    );
  }

  void _showContactDetails(TimeZoneContact contact) {
    final availability = _contactService.checkAvailability(contact);
    final bestTime = _contactService.getBestTimeToCallToday(contact);
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Avatar and name
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: _getAvatarColor(contact.name),
                    child: Text(
                      contact.name.substring(0, 1).toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    contact.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${contact.city}, ${contact.country}',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Status card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: availability.isAvailable 
                          ? Colors.green.withValues(alpha: 0.1)
                          : Colors.grey.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              availability.isAvailable ? Icons.check_circle : Icons.schedule,
                              color: availability.isAvailable ? Colors.green : Colors.grey,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              availability.isAvailable ? 'Available Now' : 'Not Available',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: availability.isAvailable ? Colors.green : Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          availability.statusMessage,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        if (bestTime != null && !availability.isAvailable) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Best time today: ${bestTime.hour}:00',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.primaryBlue,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            // Toggle favorite
                            setState(() {
                              contact.isFavorite = !contact.isFavorite;
                            });
                            Navigator.pop(context);
                          },
                          icon: Icon(
                            contact.isFavorite ? Icons.star : Icons.star_border,
                            color: Colors.amber,
                          ),
                          label: Text(contact.isFavorite ? 'Unfavorite' : 'Favorite'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: availability.isAvailable ? () {
                            // Initiate call
                            Navigator.pop(context);
                          } : null,
                          icon: const Icon(Icons.phone),
                          label: const Text('Call'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
