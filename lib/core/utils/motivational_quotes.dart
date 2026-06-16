import 'dart:math';

class MotivationalQuotes {
  static const _quotes = [
    "We are what we repeatedly do. Excellence, then, is not an act, but a habit.",
    "The secret of your future is hidden in your daily routine.",
    "Your habits will determine your future.",
    "Don't wait for inspiration. Go after it with a club.",
    "The only way to do great work is to love what you do.",
    "It does not matter how slowly you go as long as you do not stop.",
    "Small habits, big changes.",
    "Consistency is the key to success.",
    "Focus on the process, not the outcome.",
    "Believe you can and you're halfway there.",
  ];

  static String getRandom() {
    return _quotes[Random().nextInt(_quotes.length)];
  }
}
