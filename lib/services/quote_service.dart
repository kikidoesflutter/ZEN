import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;

class QuoteService {
  static const String _apiUrl = 'https://api.quotable.io/random';

  // Fallback quotes in case API is unavailable
  static const List<Map<String, String>> _fallbackQuotes = [
    {
      'text': 'The only way to do great work is to love what you do.',
      'author': 'Steve Jobs'
    },
    {
      'text': 'Success is not final, failure is not fatal: it is the courage to continue that counts.',
      'author': 'Winston Churchill'
    },
    {
      'text': 'The future belongs to those who believe in the beauty of their dreams.',
      'author': 'Eleanor Roosevelt'
    },
    {
      'text': 'It is during our darkest moments that we must focus to see the light.',
      'author': 'Aristotle'
    },
    {
      'text': 'Believe you can and you\'re halfway there.',
      'author': 'Theodore Roosevelt'
    },
    {
      'text': 'The only impossible journey is the one you never begin.',
      'author': 'Tony Robbins'
    },
    {
      'text': 'Success is not how high you have climbed, but how you make a positive difference to the world.',
      'author': 'Roy T. Bennett'
    },
    {
      'text': 'Don\'t watch the clock; do what it does. Keep going.',
      'author': 'Sam Levenson'
    },
    {
      'text': 'The way to get started is to quit talking and begin doing.',
      'author': 'Walt Disney'
    },
    {
      'text': 'Your limitation—it\'s only your imagination.',
      'author': 'Anonymous'
    },
    {
      'text': 'Push yourself, because no one else is going to do it for you.',
      'author': 'Anonymous'
    },
    {
      'text': 'Great things never come from comfort zones.',
      'author': 'Anonymous'
    },
    {
      'text': 'Dream it. Wish it. Do it.',
      'author': 'Anonymous'
    },
    {
      'text': 'Success doesn\'t just find you. You have to go out and get it.',
      'author': 'Anonymous'
    },
    {
      'text': 'The harder you work for something, the greater you\'ll feel when you achieve it.',
      'author': 'Anonymous'
    },
  ];

  static Future<Map<String, String>> getDailyQuote() async {
    try {
      // Try to fetch from API first
      final response = await http.get(
        Uri.parse('$_apiUrl?tags=motivational|inspirational&maxLength=150'),
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'text': data['content'] ?? _getRandomFallbackQuote()['text']!,
          'author': data['author'] ?? _getRandomFallbackQuote()['author']!,
        };
      } else {
        print('Quote API returned status code: ${response.statusCode}');
        return _getRandomFallbackQuote();
      }
    } catch (e) {
      // Return fallback quote if API fails
      print('Quote API error: $e');
      return _getRandomFallbackQuote();
    }
  }

  static Map<String, String> _getRandomFallbackQuote() {
    final random = Random();
    return _fallbackQuotes[random.nextInt(_fallbackQuotes.length)];
  }

  static Future<List<Map<String, String>>> getMotivationalQuotes({int count = 5}) async {
    final quotes = <Map<String, String>>[];

    try {
      for (int i = 0; i < count; i++) {
        final response = await http.get(
          Uri.parse('$_apiUrl?tags=motivational|inspirational&maxLength=150'),
        ).timeout(const Duration(seconds: 3));

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          quotes.add({
            'text': data['content'],
            'author': data['author'],
          });
        }

        // Small delay between requests to be respectful to the API
        await Future.delayed(const Duration(milliseconds: 200));
      }
    } catch (e) {
      // If API fails, return shuffled fallback quotes
      final shuffled = List<Map<String, String>>.from(_fallbackQuotes);
      shuffled.shuffle();
      return shuffled.take(count).toList();
    }

    // If we didn't get enough quotes from API, fill with fallbacks
    if (quotes.length < count) {
      final needed = count - quotes.length;
      final shuffled = List<Map<String, String>>.from(_fallbackQuotes);
      shuffled.shuffle();
      quotes.addAll(shuffled.take(needed));
    }

    return quotes;
  }

  static List<Map<String, String>> getCategoryQuotes(String category) {
    final categoryQuotes = <String, List<Map<String, String>>>{
      'work': [
        {'text': 'Choose a job you love, and you will never have to work a day in your life.', 'author': 'Confucius'},
        {'text': 'The only way to do great work is to love what you do.', 'author': 'Steve Jobs'},
        {'text': 'Opportunities don\'t happen. You create them.', 'author': 'Chris Grosser'},
      ],
      'health': [
        {'text': 'Take care of your body. It\'s the only place you have to live.', 'author': 'Jim Rohn'},
        {'text': 'Health is a state of complete harmony of the body, mind and spirit.', 'author': 'B.K.S. Iyengar'},
        {'text': 'The groundwork for all happiness is good health.', 'author': 'Leigh Hunt'},
      ],
      'learning': [
        {'text': 'Live as if you were to die tomorrow. Learn as if you were to live forever.', 'author': 'Mahatma Gandhi'},
        {'text': 'The more that you read, the more things you will know. The more that you learn, the more places you\'ll go.', 'author': 'Dr. Seuss'},
        {'text': 'Education is the most powerful weapon which you can use to change the world.', 'author': 'Nelson Mandela'},
      ],
    };

    return categoryQuotes[category.toLowerCase()] ?? _fallbackQuotes.take(3).toList();
  }
}
