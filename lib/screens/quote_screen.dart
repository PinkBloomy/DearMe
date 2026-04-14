import 'package:flutter/material.dart';

class QuoteScreen extends StatefulWidget {
  const QuoteScreen({super.key});

  @override
  State<QuoteScreen> createState() => _QuoteScreenState();
}

class _QuoteScreenState extends State<QuoteScreen> {
  static const pink = Color(0xFFC0445A);

  // Built-in quotes list — no internet needed
  final List<Map<String, String>> _quotes = [
    {
      'text': 'The only way to do great work is to love what you do.',
      'author': 'Steve Jobs',
    },
    {
      'text': 'Believe you can and you\'re halfway there.',
      'author': 'Theodore Roosevelt',
    },
    {
      'text': 'It always seems impossible until it\'s done.',
      'author': 'Nelson Mandela',
    },
    {
      'text': 'In the middle of every difficulty lies opportunity.',
      'author': 'Albert Einstein',
    },
    {'text': 'You are enough, just as you are.', 'author': 'Meghan Markle'},
    {
      'text': 'Keep going. Everything you need will come to you.',
      'author': 'Unknown',
    },
    {
      'text': 'Start where you are. Use what you have. Do what you can.',
      'author': 'Arthur Ashe',
    },
    {
      'text': 'Be yourself; everyone else is already taken.',
      'author': 'Oscar Wilde',
    },
    {
      'text': 'The secret of getting ahead is getting started.',
      'author': 'Mark Twain',
    },
    {'text': 'Your only limit is your mind.', 'author': 'Unknown'},
    {'text': 'Small steps every day lead to big changes.', 'author': 'Unknown'},
    {
      'text': 'Difficult roads often lead to beautiful destinations.',
      'author': 'Unknown',
    },
    {
      'text': 'Don\'t watch the clock; do what it does. Keep going.',
      'author': 'Sam Levenson',
    },
    {
      'text':
          'Every day is a new beginning. Take a deep breath and start again.',
      'author': 'Unknown',
    },
    {
      'text': 'You don\'t have to be perfect to be amazing.',
      'author': 'Unknown',
    },
  ];

  // Pick quote based on today's date — same quote all day, changes tomorrow
  late Map<String, String> _todayQuote;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    final dayOfYear = DateTime.now()
        .difference(DateTime(DateTime.now().year))
        .inDays;
    _currentIndex = dayOfYear % _quotes.length;
    _todayQuote = _quotes[_currentIndex];
  }

  void _nextQuote() {
    setState(() {
      _currentIndex = (_currentIndex + 1) % _quotes.length;
      _todayQuote = _quotes[_currentIndex];
    });
  }

  void _previousQuote() {
    setState(() {
      _currentIndex = (_currentIndex - 1 + _quotes.length) % _quotes.length;
      _todayQuote = _quotes[_currentIndex];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDE8ED),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text(
          'Quote of the Day',
          style: TextStyle(color: pink, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFCCE4F5), Color(0xFFF5DDE5)],
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Quote icon
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(32),
                  ),
                  child: const Icon(Icons.format_quote, color: pink, size: 36),
                ),
                const SizedBox(height: 32),

                // Quote card
                Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '"${_todayQuote['text']}"',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          fontStyle: FontStyle.italic,
                          height: 1.6,
                          color: Color(0xFF4A4A4A),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        '— ${_todayQuote['author']}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: pink,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Navigation buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: _previousQuote,
                      icon: const Icon(Icons.arrow_back_ios, color: pink),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      '${_currentIndex + 1} / ${_quotes.length}',
                      style: const TextStyle(
                        color: pink,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 16),
                    IconButton(
                      onPressed: _nextQuote,
                      icon: const Icon(Icons.arrow_forward_ios, color: pink),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
