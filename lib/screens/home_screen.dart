import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import '../models/goal.dart';
import '../providers/goal_provider.dart';
import '../providers/user_provider.dart';
import '../providers/timer_provider.dart';
import '../services/quote_service.dart';
import '../widgets/goal_card.dart';
import '../widgets/stats_card.dart';
import '../widgets/achievement_badge.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _dailyQuote = "";
  String _quoteAuthor = "";
  bool _isLoadingQuote = true;

  @override
  void initState() {
    super.initState();
    _loadDailyQuote();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserProvider>().updateStreak();
    });
  }

  Future<void> _loadDailyQuote() async {
    setState(() {
      _isLoadingQuote = true;
    });
    try {
      final quote = await QuoteService.getDailyQuote();
      setState(() {
        _dailyQuote = quote['text'] ?? "Stay focused and never give up!";
        _quoteAuthor = quote['author'] ?? "Anonymous";
        _isLoadingQuote = false;
      });
    } catch (e) {
      setState(() {
        _dailyQuote = "The only way to do great work is to love what you do.";
        _quoteAuthor = "Steve Jobs";
        _isLoadingQuote = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadDailyQuote,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 24),
                _buildQuoteCard(),
                const SizedBox(height: 24),
                _buildStatsOverview(),
                const SizedBox(height: 24),
                _buildQuickActions(),
                const SizedBox(height: 24),
                _buildTodayGoals(),
                const SizedBox(height: 24),
                _buildRecentAchievements(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        final user = userProvider.user;
        if (user == null) return const SizedBox();

        return Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hello, ${user.name}! 👋',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Level ${user.level} • ${user.streakDays} day streak 🔥',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            CircleAvatar(
              radius: 24,
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Text(
                user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildQuoteCard() {
    return Card(
      elevation: 2,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [
              Theme.of(context).colorScheme.primaryContainer,
              Theme.of(context).colorScheme.secondaryContainer,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.format_quote,
              size: 32,
              color: Theme.of(context).colorScheme.onPrimaryContainer,
            ),
            const SizedBox(height: 12),
            if (_isLoadingQuote)
              Row(
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _dailyQuote,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              )
            else
              AnimatedTextKit(
                animatedTexts: [
                  TypewriterAnimatedText(
                    _dailyQuote,
                    textStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                      fontStyle: FontStyle.italic,
                    ),
                    speed: const Duration(milliseconds: 50),
                  ),
                ],
                totalRepeatCount: 1,
              ),
            const SizedBox(height: 8),
            if (!_isLoadingQuote)
              Text(
                '— $_quoteAuthor',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onPrimaryContainer.withOpacity(0.8),
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsOverview() {
    return Consumer2<GoalProvider, TimerProvider>(
      builder: (context, goalProvider, timerProvider, child) {
        return Row(
          children: [
            Expanded(
              child: StatsCard(
                title: 'Goals',
                value: '${goalProvider.completedGoals.length}/${goalProvider.goals.length}',
                subtitle: '${goalProvider.completionRate}% complete',
                icon: Icons.flag,
                color: Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatsCard(
                title: 'Focus Time',
                value: timerProvider.todayFocusTime,
                subtitle: '${timerProvider.completedPomodoros} sessions',
                icon: Icons.timer,
                color: Colors.orange,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                'Start Focus',
                Icons.play_circle_fill,
                Colors.green,
                    () {
                  context.read<TimerProvider>().startTimer();
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionButton(
                'Add Goal',
                Icons.add_circle,
                Colors.purple,
                    () => _showAddGoalDialog(),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton(String title, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTodayGoals() {
    return Consumer<GoalProvider>(
      builder: (context, goalProvider, child) {
        final todayGoals = goalProvider.todayGoals;
        final urgentGoals = goalProvider.urgentGoals;
        final activeGoals = goalProvider.activeGoals.take(3).toList();

        // Prioritize today's goals, then urgent goals, then active goals
        final displayGoals = <Goal>[];
        displayGoals.addAll(todayGoals);

        for (final goal in urgentGoals) {
          if (!displayGoals.any((g) => g.id == goal.id) && displayGoals.length < 3) {
            displayGoals.add(goal);
          }
        }

        for (final goal in activeGoals) {
          if (!displayGoals.any((g) => g.id == goal.id) && displayGoals.length < 3) {
            displayGoals.add(goal);
          }
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Today\'s Focus',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (displayGoals.isNotEmpty)
                      Text(
                        '${displayGoals.length} goal${displayGoals.length == 1 ? '' : 's'} to focus on',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
                if (goalProvider.activeGoals.isNotEmpty)
                  TextButton.icon(
                    onPressed: () {
                      // Navigate to goals screen - you can implement this navigation
                      DefaultTabController.of(context)?.animateTo(1);
                    },
                    icon: const Icon(Icons.arrow_forward, size: 16),
                    label: const Text('View All'),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (displayGoals.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Icon(
                        goalProvider.goals.isEmpty
                            ? Icons.add_task
                            : Icons.check_circle_outline,
                        size: 48,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        goalProvider.goals.isEmpty
                            ? 'No goals yet!'
                            : 'No urgent goals today!',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        goalProvider.goals.isEmpty
                            ? 'Tap "Add Goal" to get started'
                            : 'Great job staying on top of your tasks',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (goalProvider.goals.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: ElevatedButton.icon(
                            onPressed: () => _showAddGoalDialog(),
                            icon: const Icon(Icons.add),
                            label: const Text('Add Your First Goal'),
                          ),
                        ),
                    ],
                  ),
                ),
              )
            else
              ...displayGoals.asMap().entries.map((entry) {
                final index = entry.key;
                final goal = entry.value;
                final isToday = todayGoals.contains(goal);
                final isUrgent = urgentGoals.contains(goal);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: isToday
                            ? Colors.red.withOpacity(0.1)
                            : isUrgent
                            ? Colors.orange.withOpacity(0.1)
                            : Theme.of(context).colorScheme.primaryContainer,
                        child: Icon(
                          isToday
                              ? Icons.today
                              : isUrgent
                              ? Icons.warning_amber
                              : Icons.flag,
                          color: isToday
                              ? Colors.red
                              : isUrgent
                              ? Colors.orange
                              : Theme.of(context).colorScheme.onPrimaryContainer,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        goal.title,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          decoration: goal.isCompleted ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (goal.description.isNotEmpty)
                            Text(
                              goal.description,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: isToday
                                      ? Colors.red.withOpacity(0.1)
                                      : isUrgent
                                      ? Colors.orange.withOpacity(0.1)
                                      : Theme.of(context).colorScheme.primaryContainer.withOpacity(0.5),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  isToday
                                      ? 'Due Today'
                                      : isUrgent
                                      ? 'Urgent'
                                      : goal.priority.displayName,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                    color: isToday
                                        ? Colors.red
                                        : isUrgent
                                        ? Colors.orange
                                        : Theme.of(context).colorScheme.onPrimaryContainer,
                                  ),
                                ),
                              ),
                              if (goal.deadline != null) ...[
                                const SizedBox(width: 8),
                                Icon(
                                  Icons.schedule,
                                  size: 12,
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  '${goal.deadline!.day}/${goal.deadline!.month}',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                      trailing: Checkbox(
                        value: goal.isCompleted,
                        onChanged: (value) {
                          goalProvider.toggleGoalCompletion(goal.id);
                        },
                      ),
                      onTap: () {
                        // Navigate to goal details or goals screen
                        DefaultTabController.of(context)?.animateTo(1);
                      },
                    ),
                  ),
                );
              }),
          ],
        );
      },
    );
  }

  Widget _buildRecentAchievements() {
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        final user = userProvider.user;
        if (user == null || user.achievements.isEmpty) {
          return const SizedBox();
        }

        final recentAchievements = user.achievements
            .take(3)
            .toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recent Achievements',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: recentAchievements.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: AchievementBadge(
                      achievement: recentAchievements[index],
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  void _showAddGoalDialog() {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    GoalCategory selectedCategory = GoalCategory.personal;
    GoalPriority selectedPriority = GoalPriority.medium;
    DateTime? selectedDeadline;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add New Goal'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Goal Title',
                    hintText: 'Enter your goal title',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descriptionController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText: 'Describe your goal',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<GoalCategory>(
                  value: selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  items: GoalCategory.values.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category.displayName),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedCategory = value!;
                    });
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<GoalPriority>(
                  value: selectedPriority,
                  decoration: const InputDecoration(
                    labelText: 'Priority',
                    border: OutlineInputBorder(),
                  ),
                  items: GoalPriority.values.map((priority) {
                    return DropdownMenuItem(
                      value: priority,
                      child: Text(priority.displayName),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedPriority = value!;
                    });
                  },
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: const Text('Deadline'),
                  subtitle: Text(
                    selectedDeadline != null
                        ? '${selectedDeadline!.day}/${selectedDeadline!.month}/${selectedDeadline!.year}'
                        : 'No deadline set',
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now().add(const Duration(days: 7)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setState(() {
                        selectedDeadline = date;
                      });
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter a goal title')),
                  );
                  return;
                }

                final goal = Goal(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  title: titleController.text.trim(),
                  description: descriptionController.text.trim(),
                  createdAt: DateTime.now(),
                  deadline: selectedDeadline,
                  category: selectedCategory,
                  priority: selectedPriority,
                );

                context.read<GoalProvider>().addGoal(goal);
                context.read<UserProvider>().addFirstGoalAchievement();

                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Goal added successfully!')),
                );
              },
              child: const Text('Add Goal'),
            ),
          ],
        ),
      ),
    );
  }
}
