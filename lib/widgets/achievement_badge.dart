import 'package:flutter/material.dart';
import '../models/user.dart';

class AchievementBadge extends StatelessWidget {
  final Achievement achievement;
  final bool isLocked;

  const AchievementBadge({
    super.key,
    required this.achievement,
    this.isLocked = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: isLocked
                  ? LinearGradient(
                      colors: [Colors.grey[400]!, Colors.grey[600]!],
                    )
                  : LinearGradient(
                      colors: [
                        _getAchievementColor().withOpacity(0.8),
                        _getAchievementColor(),
                      ],
                    ),
              boxShadow: [
                BoxShadow(
                  color: isLocked 
                      ? Colors.grey.withOpacity(0.3)
                      : _getAchievementColor().withOpacity(0.4),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              _getAchievementIcon(),
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            achievement.title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: isLocked 
                  ? Colors.grey[600]
                  : Theme.of(context).colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Color _getAchievementColor() {
    switch (achievement.type) {
      case AchievementType.firstGoal:
        return Colors.green;
      case AchievementType.streak:
        return Colors.orange;
      case AchievementType.category:
        return Colors.purple;
      case AchievementType.points:
        return Colors.blue;
      case AchievementType.level:
        return Colors.amber;
      case AchievementType.special:
        return Colors.pink;
    }
  }

  IconData _getAchievementIcon() {
    switch (achievement.iconName.toLowerCase()) {
      case 'flag':
        return Icons.flag;
      case 'fire':
        return Icons.local_fire_department;
      case 'star':
        return Icons.star;
      case 'crown':
        return Icons.workspace_premium;
      case 'trophy':
        return Icons.emoji_events;
      case 'medal':
        return Icons.military_tech;
      case 'diamond':
        return Icons.diamond;
      case 'rocket':
        return Icons.rocket_launch;
      case 'target':
        return Icons.gps_fixed;
      case 'lightning':
        return Icons.flash_on;
      default:
        return Icons.emoji_events;
    }
  }
}
