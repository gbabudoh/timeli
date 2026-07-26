import 'package:flutter/material.dart';
import '../../ui/app_theme.dart';
import 'jet_lag_model.dart';
import 'jet_lag_service.dart';

class AddTripDialog extends StatefulWidget {
  final Function(Trip) onTripAdded;

  const AddTripDialog({
    super.key,
    required this.onTripAdded,
  });

  @override
  State<AddTripDialog> createState() => _AddTripDialogState();
}

class _AddTripDialogState extends State<AddTripDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _service = JetLagService();
  
  String? _fromTimeZone;
  String? _toTimeZone;
  DateTime _departureDate = DateTime.now().add(const Duration(days: 1));
  DateTime? _returnDate;
  bool _isRoundTrip = false;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue.withOpacity(0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.flight_takeoff,
                    color: AppTheme.primaryBlue,
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Add New Trip',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      padding: const EdgeInsets.all(8),
                    ),
                  ),
                ],
              ),
            ),
            
            // Form
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Trip name
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Trip Name',
                          hintText: 'e.g., Tokyo Business Trip',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a trip name';
                          }
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // From location
                      DropdownButtonFormField<String>(
                        initialValue: _fromTimeZone,
                        decoration: const InputDecoration(
                          labelText: 'From',
                          hintText: 'Select departure city',
                        ),
                        items: _service.getSampleDestinations().map((timeZone) {
                          return DropdownMenuItem(
                            value: timeZone,
                            child: Text(_service.getTimeZoneDisplayName(timeZone)),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _fromTimeZone = value;
                          });
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Please select departure city';
                          }
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // To location
                      DropdownButtonFormField<String>(
                        initialValue: _toTimeZone,
                        decoration: const InputDecoration(
                          labelText: 'To',
                          hintText: 'Select destination city',
                        ),
                        items: _service.getSampleDestinations().map((timeZone) {
                          return DropdownMenuItem(
                            value: timeZone,
                            child: Text(_service.getTimeZoneDisplayName(timeZone)),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _toTimeZone = value;
                          });
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Please select destination city';
                          }
                          if (value == _fromTimeZone) {
                            return 'Destination must be different from departure';
                          }
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Departure date
                      InkWell(
                        onTap: _selectDepartureDate,
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Departure Date',
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(_formatDate(_departureDate)),
                              const Icon(Icons.calendar_today),
                            ],
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Round trip toggle
                      CheckboxListTile(
                        title: const Text('Round Trip'),
                        subtitle: const Text('Include return journey'),
                        value: _isRoundTrip,
                        onChanged: (value) {
                          setState(() {
                            _isRoundTrip = value ?? false;
                            if (!_isRoundTrip) {
                              _returnDate = null;
                            }
                          });
                        },
                        contentPadding: EdgeInsets.zero,
                        activeColor: AppTheme.primaryBlue,
                      ),
                      
                      // Return date (if round trip)
                      if (_isRoundTrip) ...[
                        const SizedBox(height: 12),
                        InkWell(
                          onTap: _selectReturnDate,
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Return Date',
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(_returnDate != null 
                                  ? _formatDate(_returnDate!) 
                                  : 'Select return date'),
                                const Icon(Icons.calendar_today),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            
            // Actions
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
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
                      onPressed: _addTrip,
                      child: const Text('Add Trip'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _selectDepartureDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _departureDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (date != null) {
      setState(() {
        _departureDate = date;
        // Reset return date if it's before departure
        if (_returnDate != null && _returnDate!.isBefore(date)) {
          _returnDate = null;
        }
      });
    }
  }

  void _selectReturnDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _returnDate ?? _departureDate.add(const Duration(days: 7)),
      firstDate: _departureDate.add(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (date != null) {
      setState(() {
        _returnDate = date;
      });
    }
  }

  void _addTrip() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    
    if (_isRoundTrip && _returnDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a return date for round trip'),
        ),
      );
      return;
    }

    final trip = Trip()
      ..name = _nameController.text.trim()
      ..fromTimeZone = _fromTimeZone!
      ..toTimeZone = _toTimeZone!
      ..departureDate = _departureDate
      ..returnDate = _returnDate
      ..isRoundTrip = _isRoundTrip
      ..createdAt = DateTime.now()
      ..updatedAt = DateTime.now();

    widget.onTripAdded(trip);
    Navigator.pop(context);
  }

  String _formatDate(DateTime date) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                   'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }
}