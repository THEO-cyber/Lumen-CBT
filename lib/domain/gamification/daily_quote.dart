import 'dart:math';

/// A small, fully offline set of motivational quotes shared by the student
/// dashboard (picked deterministically, once per day) and the splash
/// screen (picked at random, once per launch).
class DailyQuote {
  const DailyQuote._();

  static const List<String> _quotes = [
    'Success is the sum of small efforts repeated day in and day out.',
    'The expert in anything was once a beginner.',
    'It does not matter how slowly you go, as long as you do not stop.',
    'Discipline is choosing between what you want now and what you want most.',
    'Every exam is a chance to show how far you have come.',
    'Hard work beats talent when talent does not work hard.',
    'You do not have to be perfect, you just have to try.',
    'Mistakes are proof that you are trying.',
    'A little progress each day adds up to big results.',
    'Believe you can, and you are halfway there.',
    'The best preparation for tomorrow is doing your best today.',
    'Learning never exhausts the mind.',
    'Knowledge is light - carry it with you wherever you go.',
    'Every question you answer is a step closer to mastery.',
    'Preparation turns pressure into confidence.',
    'The grade you want starts with the habits you keep today.',
    'Stay consistent. Results always catch up with effort.',
    'Your only limit is the one you accept.',
    'Great results are built one focused session at a time.',
    'Difficult roads often lead to beautiful destinations.',
  ];

  /// Picked deterministically by day of year, so every student sees the
  /// same quote on a given day and it changes once it rolls over.
  static String forDate(DateTime date) {
    final startOfYear = DateTime(date.year, 1, 1);
    final dayOfYear = date.difference(startOfYear).inDays;
    return _quotes[dayOfYear % _quotes.length];
  }

  /// Picked at random - used by the splash screen so the quote changes
  /// every time the app is opened, not just once a day. [random] is
  /// injectable so tests can pass a seeded instance for a fixed result.
  static String random([Random? random]) {
    final r = random ?? Random();
    return _quotes[r.nextInt(_quotes.length)];
  }
}
