import 'package:flutter/material.dart';
import '../../ui/app_theme.dart';
import '../../ui/neumorphic_container.dart';
import 'jet_lag_model.dart';

class TipCard extends StatelessWidget {
  final JetLagTip tip;
  final Function(bool)? onToggleComplete;

  const TipCard({
    super.key,
    required this.tip,
    this.onToggleComplete,
  });

  @override
  Widget build(BuildContext context) {
    return NeumorphicCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with priority and completion
          Row(
            children: [
              // Priority indicator
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Color(tip.priority.colorValue).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Color(tip.priority.colorValue).withOpacity(0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _getPriorityIcon(tip.priority),
                      size: 12,
                      color: Color(tip.priority.colorValue),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      tip.priority.displayName,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Color(tip.priority.colorValue),
                      ),
                    ),
                  ],
                ),
              ),
              
              const Spacer(),
              
              // Completion checkbox
              if (onToggleComplete != null)
                Checkbox(
                  value: tip.isCompleted,
                  onChanged: (value) => onToggleComplete!(value ?? false),
                  activeColor: AppTheme.accentGreen,
                ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Title and time
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  tip.title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: tip.isCompleted 
                      ? Colors.grey.shade600 
                      : Colors.black87,
                    decoration: tip.isCompleted 
                      ? TextDecoration.lineThrough 
                      : null,
                  ),
                ),
              ),
              
              if (tip.recommendedTime != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 12,
                        color: AppTheme.primaryBlue,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        tip.recommendedTime!.formatted,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          
          const SizedBox(height: 8),
          
          // Description
          Text(
            tip.description,
            style: TextStyle(
              fontSize: 14,
              color: tip.isCompleted 
                ? Colors.grey.shade500 
                : Colors.grey.shade700,
              height: 1.4,
            ),
          ),
          
          // Category and action
          const SizedBox(height: 12),
          
          Row(
            children: [
              // Category chip
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getCategoryColor(tip.category).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _getCategoryIcon(tip.category),
                      size: 12,
                      color: _getCategoryColor(tip.category),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      tip.category.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: _getCategoryColor(tip.category),
                      ),
                    ),
                  ],
                ),
              ),
              
              const Spacer(),
              
              // Action button
              if (tip.actionText != null && !tip.isCompleted)
                TextButton(
                  onPressed: () => _handleAction(context, tip),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    minimumSize: Size.zero,
                  ),
                  child: Text(
                    tip.actionText!,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  IconData _getPriorityIcon(JetLagTipPriority priority) {
    switch (priority) {
      case JetLagTipPriority.low:
        return Icons.info_outline;
      case JetLagTipPriority.medium:
        return Icons.lightbulb_outline;
      case JetLagTipPriority.high:
        return Icons.priority_high;
      case JetLagTipPriority.critical:
        return Icons.warning;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'sleep':
        return Icons.bedtime;
      case 'light':
        return Icons.wb_sunny;
      case 'food':
        return Icons.restaurant;
      case 'exercise':
        return Icons.fitness_center;
      case 'general':
      default:
        return Icons.tips_and_updates;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'sleep':
        return Colors.indigo;
      case 'light':
        return Colors.amber;
      case 'food':
        return Colors.green;
      case 'exercise':
        return Colors.red;
      case 'general':
      default:
        return Colors.blue;
    }
  }

  void _handleAction(BuildContext context, JetLagTip tip) {
    // Show action dialog or perform action
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tip.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tip.description),
            if (tip.recommendedTime != null) ...[
              const SizedBox(height: 12),
              Text(
                'Recommended time: ${tip.recommendedTime!.formatted}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          if (onToggleComplete != null)
            ElevatedButton(
              onPressed: () {
                onToggleComplete!(true);
                Navigator.pop(context);
              },
              child: const Text('Mark Complete'),
            ),
        ],
      ),
    );
  }
}