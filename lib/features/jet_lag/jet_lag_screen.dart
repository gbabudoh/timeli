import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../ui/app_theme.dart';
import '../../ui/neumorphic_container.dart';
import 'jet_lag_model.dart';
import 'jet_lag_service.dart';
import 'trip_card.dart';
import 'tip_card.dart';
import 'add_trip_dialog.dart';

class JetLagScreen extends ConsumerStatefulWidget {
  const JetLagScreen({super.key});

  @override
  ConsumerState<JetLagScreen> createState() => _JetLagScreenState();
}

class _JetLagScreenState extends ConsumerState<JetLagScreen> {
  final _service = JetLagService();
  
  List<Trip> _trips = [];
  Trip? _activeTrip;
  JetLagAnalysis? _currentAnalysis;

  @override
  void initState() {
    super.initState();
    _loadTrips();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              _buildHeader(),
              
              const SizedBox(height: 24),
              
              // Active trip section
              if (_activeTrip != null && _currentAnalysis != null)
                _buildActiveTripSection()
              else
                _buildNoActiveTripSection(),
              
              const SizedBox(height: 24),
              
              // All trips section
              _buildTripsSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Jet-Lag Genius',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ),
            Text(
              'Smart travel wellness assistant',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
        IconButton(
          onPressed: _showAddTripDialog,
          icon: const Icon(
            Icons.add,
            color: Colors.white,
          ),
          style: IconButton.styleFrom(
            backgroundColor: AppTheme.primaryBlue,
            padding: const EdgeInsets.all(12),
          ),
        ),
      ],
    );
  }

  Widget _buildActiveTripSection() {
    final trip = _activeTrip!;
    final analysis = _currentAnalysis!;
    final daysUntil = _service.getDaysUntilDeparture(trip.departureDate);
    final activeTips = _service.getActiveTips(analysis, trip.departureDate);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Trip overview card
        NeumorphicCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          trip.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_service.getTimeZoneDisplayName(trip.fromTimeZone)} → ${_service.getTimeZoneDisplayName(trip.toTimeZone)}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Color(analysis.severity.colorValue).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Color(analysis.severity.colorValue).withOpacity(0.3),
                      ),
                    ),
                    child: Text(
                      analysis.severity.displayName,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(analysis.severity.colorValue),
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Trip stats
              Row(
                children: [
                  Expanded(
                    child: _buildStatItem(
                      icon: Icons.schedule,
                      label: 'Time Difference',
                      value: '${analysis.timeZoneDifference.abs()}h',
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 40,
                    color: Colors.grey.shade300,
                  ),
                  Expanded(
                    child: _buildStatItem(
                      icon: Icons.calendar_today,
                      label: daysUntil >= 0 ? 'Days Until' : 'Days Since',
                      value: '${daysUntil.abs()}',
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 40,
                    color: Colors.grey.shade300,
                  ),
                  Expanded(
                    child: _buildStatItem(
                      icon: Icons.healing,
                      label: 'Recovery',
                      value: '${analysis.estimatedRecoveryDays}d',
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Summary
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  analysis.summary,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.blue.shade700,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 20),
        
        // Active tips
        if (activeTips.isNotEmpty) ...[
          Text(
            daysUntil > 0 
              ? 'Preparation Tips'
              : daysUntil == 0 
                ? 'During Flight'
                : 'Recovery Tips',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          
          const SizedBox(height: 16),
          
          ...activeTips.map((tip) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TipCard(
              tip: tip,
              onToggleComplete: (completed) => _toggleTipComplete(tip, completed),
            ),
          )),
        ],
      ],
    );
  }

  Widget _buildNoActiveTripSection() {
    return NeumorphicCard(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(40),
        child: Column(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.flight_takeoff,
                size: 40,
                color: AppTheme.primaryBlue,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Plan Your Next Trip',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add a trip to get personalized jet lag recovery tips and preparation advice.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _showAddTripDialog,
              icon: const Icon(Icons.add),
              label: const Text('Add Trip'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTripsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Your Trips',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            if (_trips.isNotEmpty)
              TextButton(
                onPressed: _showAddTripDialog,
                child: const Text('Add Trip'),
              ),
          ],
        ),
        
        const SizedBox(height: 16),
        
        if (_trips.isEmpty)
          NeumorphicCard(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(30),
              child: Column(
                children: [
                  Icon(
                    Icons.luggage,
                    size: 48,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No trips yet',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Add your first trip to get started',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          ..._trips.map((trip) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TripCard(
              trip: trip,
              isActive: trip.id == _activeTrip?.id,
              onTap: () => _selectTrip(trip),
              onDelete: () => _deleteTrip(trip),
            ),
          )),
      ],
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
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  void _loadTrips() {
    // For demo purposes, create sample trips
    setState(() {
      _trips = [
        Trip()
          ..id = '1'
          ..name = 'Tokyo Business Trip'
          ..fromTimeZone = 'America/New_York'
          ..toTimeZone = 'Asia/Tokyo'
          ..departureDate = DateTime.now().add(const Duration(days: 5))
          ..isRoundTrip = true
          ..returnDate = DateTime.now().add(const Duration(days: 12)),
        
        Trip()
          ..id = '2'
          ..name = 'London Vacation'
          ..fromTimeZone = 'America/Los_Angeles'
          ..toTimeZone = 'Europe/London'
          ..departureDate = DateTime.now().add(const Duration(days: 15))
          ..isRoundTrip = true
          ..returnDate = DateTime.now().add(const Duration(days: 22)),
      ];
      
      if (_trips.isNotEmpty) {
        _selectTrip(_trips.first);
      }
    });
  }

  void _selectTrip(Trip trip) {
    setState(() {
      _activeTrip = trip;
      _currentAnalysis = _service.analyzeTrip(
        fromTimeZone: trip.fromTimeZone,
        toTimeZone: trip.toTimeZone,
        departureDate: trip.departureDate,
        returnDate: trip.returnDate,
      );
    });
  }

  void _showAddTripDialog() {
    showDialog(
      context: context,
      builder: (context) => AddTripDialog(
        onTripAdded: (trip) {
          setState(() {
            _trips.add(trip);
            _selectTrip(trip);
          });
        },
      ),
    );
  }

  void _deleteTrip(Trip trip) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Trip'),
        content: Text('Are you sure you want to delete "${trip.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _trips.remove(trip);
                if (_activeTrip?.id == trip.id) {
                  _activeTrip = null;
                  _currentAnalysis = null;
                  if (_trips.isNotEmpty) {
                    _selectTrip(_trips.first);
                  }
                }
              });
              Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _toggleTipComplete(JetLagTip tip, bool completed) {
    // In a real app, this would update the tip's completion status
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          completed 
            ? 'Tip marked as complete!' 
            : 'Tip marked as incomplete',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}