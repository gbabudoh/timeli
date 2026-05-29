import 'package:flutter/material.dart';
import '../../ui/app_theme.dart';
import '../../ui/neumorphic_container.dart';
import 'jet_lag_model.dart';
import 'jet_lag_service.dart';

class TripCard extends StatelessWidget {
  final Trip trip;
  final bool isActive;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const TripCard({
    super.key,
    required this.trip,
    this.isActive = false,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final service = JetLagService();
    final daysUntil = service.getDaysUntilDeparture(trip.departureDate);
    
    return NeumorphicCard(
      onTap: onTap,
      child: Container(
        decoration: isActive
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppTheme.primaryBlue.withOpacity(0.3),
                width: 2,
              ),
            )
          : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with trip name and actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trip.name,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isActive ? AppTheme.primaryBlue : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${service.getTimeZoneDisplayName(trip.fromTimeZone)} → ${service.getTimeZoneDisplayName(trip.toTimeZone)}',
                        style: TextStyle(
                          fontSize: 14,
                          color: isActive 
                            ? AppTheme.primaryBlue.withOpacity(0.7)
                            : Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isActive)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryBlue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Active',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.primaryBlue,
                          ),
                        ),
                      ),
                    
                    const SizedBox(width: 8),
                    
                    if (onDelete != null)
                      IconButton(
                        onPressed: onDelete,
                        icon: Icon(
                          Icons.delete_outline,
                          size: 18,
                          color: Colors.grey.shade400,
                        ),
                        style: IconButton.styleFrom(
                          padding: const EdgeInsets.all(4),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Trip details
            Row(
              children: [
                Expanded(
                  child: _buildDetailItem(
                    icon: Icons.flight_takeoff,
                    label: 'Departure',
                    value: _formatDate(trip.departureDate),
                  ),
                ),
                
                if (trip.isRoundTrip && trip.returnDate != null) ...[
                  Container(
                    width: 1,
                    height: 40,
                    color: Colors.grey.shade300,
                  ),
                  Expanded(
                    child: _buildDetailItem(
                      icon: Icons.flight_land,
                      label: 'Return',
                      value: _formatDate(trip.returnDate!),
                    ),
                  ),
                ],
                
                Container(
                  width: 1,
                  height: 40,
                  color: Colors.grey.shade300,
                ),
                Expanded(
                  child: _buildDetailItem(
                    icon: daysUntil >= 0 ? Icons.schedule : Icons.check_circle,
                    label: daysUntil >= 0 ? 'In ${daysUntil}d' : 'Completed',
                    value: daysUntil >= 0 ? 'Upcoming' : '${daysUntil.abs()}d ago',
                  ),
                ),
              ],
            ),
            
            // Trip status bar
            if (daysUntil >= 0) ...[
              const SizedBox(height: 16),
              _buildStatusBar(daysUntil),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Icon(
          icon,
          size: 16,
          color: isActive ? AppTheme.primaryBlue : Colors.grey.shade600,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: isActive ? AppTheme.primaryBlue : Colors.grey.shade600,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isActive ? AppTheme.primaryBlue : Colors.black87,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildStatusBar(int daysUntil) {
    String statusText;
    Color statusColor;
    
    if (daysUntil > 7) {
      statusText = 'Planning Phase';
      statusColor = Colors.blue;
    } else if (daysUntil > 3) {
      statusText = 'Preparation Phase';
      statusColor = Colors.orange;
    } else if (daysUntil > 0) {
      statusText = 'Final Preparation';
      statusColor = Colors.red;
    } else {
      statusText = 'Travel Day';
      statusColor = Colors.green;
    }
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        statusText,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: statusColor,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                   'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}';
  }
}