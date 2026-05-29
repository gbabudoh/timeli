import 'package:flutter/material.dart';
import '../../ui/app_theme.dart';
import 'contact_model.dart';
import 'contact_service.dart';

class AddContactDialog extends StatefulWidget {
  final Function(TimeZoneContact) onContactAdded;

  const AddContactDialog({
    super.key,
    required this.onContactAdded,
  });

  @override
  State<AddContactDialog> createState() => _AddContactDialogState();
}

class _AddContactDialogState extends State<AddContactDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  
  final _contactService = ContactService();
  String? _selectedTimeZone;
  String? _selectedCity;
  String? _selectedCountry;
  bool _isFavorite = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    const Icon(Icons.person_add, color: AppTheme.primaryBlue),
                    const SizedBox(width: 12),
                    const Text(
                      'Add Contact',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                
                const SizedBox(height: 20),
                
                // Name field
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a name';
                    }
                    return null;
                  },
                ),
                
                const SizedBox(height: 16),
                
                // Email field
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email (optional)',
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Phone field
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone (optional)',
                    prefixIcon: Icon(Icons.phone),
                    border: OutlineInputBorder(),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Time zone selection
                const Text(
                  'Location & Time Zone',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                
                // Popular cities grid
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _contactService.getPopularTimeZones().map((tz) {
                    final isSelected = _selectedTimeZone == tz['zone'];
                    return ChoiceChip(
                      label: Text(tz['city']!),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedTimeZone = tz['zone'];
                            _selectedCity = tz['city'];
                            _selectedCountry = tz['country'];
                          } else {
                            _selectedTimeZone = null;
                            _selectedCity = null;
                            _selectedCountry = null;
                          }
                        });
                      },
                      selectedColor: AppTheme.primaryBlue.withValues(alpha: 0.2),
                    );
                  }).toList(),
                ),
                
                if (_selectedTimeZone == null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Please select a city/time zone',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.red.shade400,
                    ),
                  ),
                ],
                
                const SizedBox(height: 16),
                
                // Favorite toggle
                SwitchListTile(
                  title: const Text('Add to Favorites'),
                  subtitle: const Text('Quick access to this contact'),
                  value: _isFavorite,
                  onChanged: (value) => setState(() => _isFavorite = value),
                  contentPadding: EdgeInsets.zero,
                ),
                
                const SizedBox(height: 20),
                
                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _saveContact,
                        child: const Text('Add Contact'),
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

  void _saveContact() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedTimeZone == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a time zone')),
      );
      return;
    }

    final contact = TimeZoneContact()
      ..name = _nameController.text.trim()
      ..email = _emailController.text.trim().isEmpty ? null : _emailController.text.trim()
      ..phoneNumber = _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim()
      ..timeZone = _selectedTimeZone!
      ..city = _selectedCity!
      ..country = _selectedCountry
      ..isFavorite = _isFavorite;

    widget.onContactAdded(contact);
    Navigator.pop(context);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${contact.name} added successfully!')),
    );
  }
}
