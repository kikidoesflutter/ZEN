import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/goal.dart';
import '../providers/goal_provider.dart';
import '../providers/user_provider.dart';

class GoalCard extends StatelessWidget {
  final Goal goal;
  final bool isCompact;
  final VoidCallback? onTap;

  const GoalCard({
    super.key,
    required this.goal,
    this.isCompact = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(isCompact ? 12 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _buildCategoryIcon(),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          goal.title,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            decoration: goal.isCompleted ? TextDecoration.lineThrough : null,
                          ),
                          maxLines: isCompact ? 1 : 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (!isCompact && goal.description.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            goal.description,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  _buildPriorityIndicator(),
                  const SizedBox(width: 8),
                  _buildCompletionButton(),
                ],
              ),
              if (!isCompact) ...[
                const SizedBox(height: 12),
                _buildProgressBar(context),
                const SizedBox(height: 8),
                _buildFooter(context),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryIcon() {
    IconData iconData;
    Color color;

    switch (goal.category) {
      case GoalCategory.work:
        iconData = Icons.work;
        color = Colors.blue;
        break;
      case GoalCategory.health:
        iconData = Icons.fitness_center;
        color = Colors.green;
        break;
      case GoalCategory.learning:
        iconData = Icons.school;
        color = Colors.purple;
        break;
      case GoalCategory.personal:
        iconData = Icons.person;
        color = Colors.orange;
        break;
      case GoalCategory.finance:
        iconData = Icons.attach_money;
        color = Colors.teal;
        break;
      case GoalCategory.social:
        iconData = Icons.people;
        color = Colors.pink;
        break;
      case GoalCategory.creative:
        iconData = Icons.palette;
        color = Colors.indigo;
        break;
      case GoalCategory.other:
        iconData = Icons.category;
        color = Colors.grey;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        iconData,
        size: isCompact ? 20 : 24,
        color: color,
      ),
    );
  }

  Widget _buildPriorityIndicator() {
    Color color;
    switch (goal.priority) {
      case GoalPriority.urgent:
        color = Colors.red;
        break;
      case GoalPriority.high:
        color = Colors.orange;
        break;
      case GoalPriority.medium:
        color = Colors.yellow;
        break;
      case GoalPriority.low:
        color = Colors.green;
        break;
    }

    return Container(
      width: 4,
      height: isCompact ? 20 : 24,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildCompletionButton() {
    return Consumer2<GoalProvider, UserProvider>(
      builder: (context, goalProvider, userProvider, child) {
        return InkWell(
          onTap: () async {
            // `goal` is the state before the toggle. A goal that already has a
            // completion on record was completed before, so un-checking and
            // re-checking it must not hand out XP again.
            final isFirstCompletion =
                !goal.isCompleted && goal.completedSessions.isEmpty;
            await goalProvider.toggleGoalCompletion(goal.id);

            if (isFirstCompletion) {
              // Goal was just completed for the first time, add experience
              await userProvider.addExperience(50);
              await userProvider.incrementCategoryStats(goal.category.name);
              
              // Check for first goal achievement
              if (goalProvider.completedGoals.length == 1) {
                await userProvider.addFirstGoalAchievement();
              }
            }
          },
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(4),
            child: Icon(
              goal.isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
              color: goal.isCompleted 
                  ? Colors.green 
                  : Theme.of(context).colorScheme.onSurfaceVariant,
              size: isCompact ? 20 : 24,
            ),
          ),
        );
      },
    );
  }

  Widget _buildProgressBar(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Progress',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            Text(
              '${goal.progress}%',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: goal.progress / 100,
          backgroundColor: Colors.grey[300],
          valueColor: AlwaysStoppedAnimation<Color>(
            goal.isCompleted ? Colors.green : Theme.of(context).colorScheme.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceVariant,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            goal.category.displayName,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const Spacer(),
        if (goal.deadline != null) ...[
          Icon(
            Icons.schedule,
            size: 16,
            color: _getDeadlineColor(),
          ),
          const SizedBox(width: 4),
          Text(
            _formatDeadline(),
            style: TextStyle(
              fontSize: 12,
              color: _getDeadlineColor(),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }

  Color _getDeadlineColor() {
    if (goal.deadline == null || goal.isCompleted) return Colors.grey;
    
    final now = DateTime.now();
    final daysUntilDeadline = goal.deadline!.difference(now).inDays;
    
    if (daysUntilDeadline < 0) return Colors.red;
    if (daysUntilDeadline <= 1) return Colors.orange;
    if (daysUntilDeadline <= 3) return Colors.yellow[700]!;
    return Colors.grey;
  }

  String _formatDeadline() {
    if (goal.deadline == null) return '';
    
    final now = DateTime.now();
    final deadline = goal.deadline!;
    final difference = deadline.difference(now);
    
    if (difference.inDays < 0) {
      return 'Overdue';
    } else if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Tomorrow';
    } else if (difference.inDays <= 7) {
      return '${difference.inDays} days';
    } else {
      return DateFormat('MMM d').format(deadline);
    }
  }
}
