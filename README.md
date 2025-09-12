# Productivity Tracker

A comprehensive Flutter productivity app designed to help users track their daily goals, manage their time effectively, and stay motivated through gamification elements.

## Features

### 🎯 Goal Tracking & Management
- Create, edit, and delete goals with categories and priorities
- Track progress with visual progress bars
- Set deadlines and get deadline reminders
- Filter goals by category, priority, and completion status
- Goal categories: Work, Health, Learning, Personal, Finance, Social, Creative, and Other

### ⏰ Time Management
- **Pomodoro Timer**: Focus sessions with customizable work/break intervals
- Timer types: Work (25min), Short Break (5min), Long Break (15min)
- Session tracking and statistics
- Auto-switching between work and break periods
- Customizable timer durations

### 💬 Motivational Quotes
- Daily inspirational quotes from external API
- Fallback quotes when offline
- Category-specific motivational quotes
- Beautiful animated quote display on home screen

### 📊 Smart Analytics & Insights
- **Overview Dashboard**: Key metrics and progress summaries
- **Weekly Activity Charts**: Visual representation of goal completion
- **Category Breakdown**: Pie charts showing goal distribution
- **Time Analytics**: Focus session statistics and trends
- **Priority Analysis**: Goals breakdown by priority levels

### 🎮 Gamification Elements
- **Experience Points (XP)**: Earn points for completing goals
- **Level System**: Progress through levels with XP requirements
- **Achievements**: Unlock badges for various milestones
- **Streak Tracking**: Daily activity streaks
- **Category Statistics**: Track progress in different life areas

### 🎨 Modern UI/UX Design
- Material 3 design system
- Dark and light theme support
- Smooth animations and transitions
- Intuitive navigation with bottom navigation bar
- Responsive design for different screen sizes

## Screenshots

The app features 5 main screens:

1. **Home Screen**: Dashboard with daily quotes, quick actions, and today's focus
2. **Goals Screen**: Complete goal management with filtering and CRUD operations
3. **Timer Screen**: Pomodoro timer with session tracking
4. **Analytics Screen**: Comprehensive charts and insights
5. **Profile Screen**: User information, achievements, and settings

## Installation

### Prerequisites
- Flutter SDK (3.5.4 or higher)
- Dart SDK
- Android Studio / VS Code
- Android/iOS device or emulator

### Dependencies
The app uses the following key packages:
- `provider: ^6.1.1` - State management
- `shared_preferences: ^2.2.2` - Local data persistence
- `http: ^1.1.0` - API calls for quotes
- `fl_chart: ^0.66.0` - Charts and analytics
- `intl: ^0.19.0` - Date formatting
- `circular_countdown_timer: ^0.2.3` - Timer UI
- `animated_text_kit: ^4.2.2` - Text animations
- `lottie: ^2.7.0` - Animations

### Setup Steps

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd productivity_tracker
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

## Architecture

### Project Structure
```
lib/
├── main.dart                 # App entry point
├── models/                   # Data models
│   ├── goal.dart            # Goal model with enums
│   └── user.dart            # User and Achievement models
├── providers/                # State management
│   ├── goal_provider.dart   # Goal state and operations
│   ├── user_provider.dart   # User data and gamification
│   └── timer_provider.dart  # Timer functionality
├── screens/                  # UI screens
│   ├── home_screen.dart     # Dashboard and overview
│   ├── goals_screen.dart    # Goal management
│   ├── timer_screen.dart    # Pomodoro timer
│   ├── analytics_screen.dart # Charts and insights
│   └── profile_screen.dart  # User profile and settings
├── services/                 # External services
│   └── quote_service.dart   # Motivational quotes API
└── widgets/                  # Reusable UI components
    ├── goal_card.dart       # Goal display widget
    ├── stats_card.dart      # Statistics display
    └── achievement_badge.dart # Achievement display
```

### State Management
The app uses the Provider pattern for state management with three main providers:
- **GoalProvider**: Manages goal CRUD operations, filtering, and statistics
- **UserProvider**: Handles user data, experience points, levels, and achievements
- **TimerProvider**: Controls Pomodoro timer functionality and session tracking

### Data Persistence
- Uses SharedPreferences for local data storage
- JSON serialization for complex objects
- Automatic data loading on app startup

## Key Features Explained

### Goal System
- **Categories**: 8 predefined categories with color coding
- **Priorities**: 4 priority levels (Low, Medium, High, Urgent)
- **Progress Tracking**: 0-100% progress with visual indicators
- **Smart Filtering**: Filter by category, priority, and completion status

### Gamification
- **XP System**: 50 XP per completed goal
- **Level Progression**: Level * 100 XP required for next level
- **Achievement Types**: First Goal, Streak, Category, Points, Level, Special
- **Streak Tracking**: Daily activity tracking with streak rewards

### Timer Features
- **Pomodoro Technique**: 25/5/15 minute intervals
- **Session Management**: Track completed sessions and total focus time
- **Auto-switching**: Automatic transition between work and breaks
- **Customization**: Adjustable timer durations

### Analytics
- **Visual Charts**: Bar charts, pie charts, and progress indicators
- **Weekly Trends**: 7-day activity visualization
- **Category Insights**: Goal distribution analysis
- **Time Tracking**: Focus session analytics

## API Integration

### Quotes API
- **Primary**: Quotable.io API for inspirational quotes
- **Fallback**: 15+ hardcoded motivational quotes
- **Error Handling**: Graceful fallback when API is unavailable
- **Caching**: Daily quote persistence

## Customization

### Themes
The app supports both light and dark themes using Material 3 design system.

### Colors
- **Primary**: Indigo (#6366F1)
- **Category Colors**: Blue, Green, Purple, Orange, Teal, Pink, Indigo, Grey
- **Priority Colors**: Red (Urgent), Orange (High), Yellow (Medium), Green (Low)

### Timer Settings
Users can customize timer durations through the settings dialog in the Timer screen.

## Future Enhancements

Potential features for future versions:
- Cloud synchronization
- Push notifications
- Advanced analytics with historical data
- Social features and goal sharing
- Habit tracking
- Calendar integration
- Export/import functionality
- Multiple user profiles

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions, please open an issue in the repository.

---

**Built with ❤️ using Flutter**
