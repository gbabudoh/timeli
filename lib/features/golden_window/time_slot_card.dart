import 'package:flutter/material.dart';
import '../../ui/app_theme.dart';
import '../../ui/neumorphic_container.dart';
import 'golden_window_model.dart';

class TimeSlotCard extends StatelessWidget {
  final TimeSlot slot;
  final VoidCallback? onTap;

  const TimeSlotCard({
    super.key,
    required this.slot,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return NeumorphicCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with time and score
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    slot.dayOfWeek,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  Text(
                    slot.formattedTimeRange,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              
              // Score indicator
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getScoreColor(slot.score).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _getScoreColor(slot.score).withOpacity(0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _getScoreIcon(slot.score),
                      size: 16,
                      color: _getScoreColor(slot.score),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${slot.score.round()}%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _getScoreColor(slot.score),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Reason
          Text(
            slot.reason,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Participant preview
          Row(
            children: [
              Expanded(
                child: _buildParticipantPreview(),
              ),
              Icon(
                Icons.chevron_right,
                color: Colors.grey.shade400,
                size: 20,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildParticipantPreview() {
    final excellentCount = slot.participants.where((p) => p.status == 'excellent').length;
    final goodCount = slot.participants.where((p) => p.status == 'good').length;
    final acceptableCount = slot.participants.where((p) => p.status == 'acceptable').length;
    final poorCount = slot.participants.where((p) => p.status == 'poor').length;
    
    return Row(
      children: [
        if (excellentCount > 0) ...[
          _buildStatusDot(Colors.green, excellentCount),
          const SizedBox(width: 4),
        ],
        if (goodCount > 0) ...[
          _buildStatusDot(Colors.blue, goodCount),
          const SizedBox(width: 4),
        ],
        if (acceptableCount > 0) ...[
          _buildStatusDot(Colors.orange, acceptableCount),
          const SizedBox(width: 4),
        ],
        if (poorCount > 0) ...[
          _buildStatusDot(Colors.red, poorCount),
          const SizedBox(width: 4),
        ],
        
        const SizedBox(width: 8),
        
        Text(
          '${slot.participants.length} participants',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusDot(Color color, int count) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 2),
        Text(
          count.toString(),
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: color,
          ),
        ),
      ],
    );
  }

  Color _getScoreColor(double score) {
    if (score >= 90) {
      return Colors.green;
    } else if (score >= 75) {
      return Colors.blue;
    } else if (score >= 60) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }

  IconData _getScoreIcon(double score) {
    if (score >= 90) {
      return Icons.star;
    } else if (score >= 75) {
      return Icons.thumb_up;
    } else if (score >= 60) {
      return Icons.schedule;
    } else {
      return Icons.warning;
    }
  }
}