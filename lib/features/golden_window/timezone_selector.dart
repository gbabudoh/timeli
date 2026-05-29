import 'package:flutter/material.dart';
import '../../ui/app_theme.dart';
import 'golden_window_service.dart';

class TimeZoneSelector extends StatefulWidget {
  final List<String> selectedTimeZones;
  final Function(List<String>) onTimeZonesChanged;

  const TimeZoneSelector({
    super.key,
    required this.selectedTimeZones,
    required this.onTimeZonesChanged,
  });

  @override
  State<TimeZoneSelector> createState() => _TimeZoneSelectorState();
}

class _TimeZoneSelectorState extends State<TimeZoneSelector> {
  final _service = GoldenWindowService();
  late List<String> _selectedTimeZones;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _selectedTimeZones = List.from(widget.selectedTimeZones);
  }

  @override
  Widget build(BuildContext context) {
    final availableTimeZones = _service.getSampleTimeZones();
    final filteredTimeZones = availableTimeZones.where((tz) {
      final displayName = _service.getTimeZoneDisplayName(tz).toLowerCase();
      return displayName.contains(_searchQuery.toLowerCase());
    }).toList();

    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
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
          
          // Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Select Time Zones',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        widget.onTimeZonesChanged(_selectedTimeZones);
                        Navigator.pop(context);
                      },
                      child: const Text('Done'),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // Search bar
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search cities...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppTheme.primaryBlue),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
              ],
            ),
          ),
          
          // Selected count
          if (_selectedTimeZones.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${_selectedTimeZones.length} time zones selected',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.primaryBlue,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          
          const SizedBox(height: 16),
          
          // Time zone list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: filteredTimeZones.length,
              itemBuilder: (context, index) {
                final timeZone = filteredTimeZones[index];
                final isSelected = _selectedTimeZones.contains(timeZone);
                final displayName = _service.getTimeZoneDisplayName(timeZone);
                
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: isSelected 
                      ? AppTheme.primaryBlue.withOpacity(0.1)
                      : Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: isSelected 
                      ? Border.all(color: AppTheme.primaryBlue.withOpacity(0.3))
                      : null,
                  ),
                  child: ListTile(
                    title: Text(
                      displayName,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: isSelected ? AppTheme.primaryBlue : Colors.black87,
                      ),
                    ),
                    subtitle: Text(
                      _getCurrentTime(timeZone),
                      style: TextStyle(
                        fontSize: 14,
                        color: isSelected 
                          ? AppTheme.primaryBlue.withOpacity(0.7)
                          : Colors.grey.shade600,
                      ),
                    ),
                    trailing: isSelected
                      ? const Icon(
                          Icons.check_circle,
                          color: AppTheme.primaryBlue,
                        )
                      : const Icon(
                          Icons.add_circle_outline,
                          color: Colors.grey,
                        ),
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          // Don't allow removing if it would leave less than 2
                          if (_selectedTimeZones.length > 2) {
                            _selectedTimeZones.remove(timeZone);
                          }
                        } else {
                          // Don't allow more than 6 time zones
                          if (_selectedTimeZones.length < 6) {
                            _selectedTimeZones.add(timeZone);
                          }
                        }
                      });
                    },
                  ),
                );
              },
            ),
          ),
          
          // Footer info
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
            child: Text(
              'Select 2-6 time zones for optimal results. More zones may limit available meeting times.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  String _getCurrentTime(String timeZone) {
    // This would use proper timezone conversion in production
    final now = DateTime.now();
    // Simplified for demo
    return 'Current: ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }
}