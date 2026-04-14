import 'package:flutter/material.dart';
import 'package:dear_me/models/diary_model.dart';
import 'package:dear_me/services/diary_service.dart';
import 'package:dear_me/screens/new_entry_screen.dart';
import 'package:intl/intl.dart';

class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key});

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  final _diaryService = DiaryService();
  bool _showFavourites = false;
  static const pink = Color(0xFFC0445A);

  Color _moodColor(String mood) {
    switch (mood) {
      case 'Positive':
        return const Color(0xFF5CBA8A);
      case 'Negative':
        return const Color(0xFFE05555);
      default:
        return const Color(0xFFF5A623);
    }
  }

  IconData _moodIcon(String mood) {
    switch (mood) {
      case 'Positive':
        return Icons.sentiment_very_satisfied;
      case 'Negative':
        return Icons.sentiment_very_dissatisfied;
      default:
        return Icons.sentiment_neutral;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDE8ED),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text(
          'DearMe',
          style: TextStyle(color: pink, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              _showFavourites ? Icons.favorite : Icons.favorite_border,
              color: pink,
            ),
            onPressed: () => setState(() => _showFavourites = !_showFavourites),
            tooltip: 'Show favourites',
          ),
        ],
      ),
      body: StreamBuilder<List<DiaryEntry>>(
        stream: _showFavourites
            ? _diaryService.getFavourites()
            : _diaryService.getEntries(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: pink));
          }

          final entries = snapshot.data ?? [];

          if (entries.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _showFavourites
                        ? Icons.favorite_border
                        : Icons.book_outlined,
                    size: 64,
                    color: Colors.pink.shade200,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _showFavourites
                        ? 'No favourite entries yet.\nTap ♡ on any entry to favourite it!'
                        : 'No entries yet.\nTap + to write your first entry!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[500], fontSize: 15),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final entry = entries[index];
              return _DiaryCard(
                entry: entry,
                moodColor: _moodColor(entry.mood),
                moodIcon: _moodIcon(entry.mood),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => NewEntryScreen(existingEntry: entry),
                  ),
                ),
                onFavourite: () =>
                    _diaryService.toggleFavourite(entry.id, entry.isFavourite),
                onDelete: () => _confirmDelete(context, entry.id),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const NewEntryScreen()),
        ),
        backgroundColor: pink,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('New Entry'),
      ),
    );
  }

  void _confirmDelete(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete entry?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              _diaryService.deleteEntry(id);
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _DiaryCard extends StatelessWidget {
  final DiaryEntry entry;
  final Color moodColor;
  final IconData moodIcon;
  final VoidCallback onTap;
  final VoidCallback onFavourite;
  final VoidCallback onDelete;

  const _DiaryCard({
    required this.entry,
    required this.moodColor,
    required this.moodIcon,
    required this.onTap,
    required this.onFavourite,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 0,
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Mood indicator
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: moodColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(moodIcon, color: moodColor, size: 22),
              ),
              const SizedBox(width: 12),

              // Title + date
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.title.isEmpty ? 'Untitled' : entry.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      DateFormat('MMM dd, yyyy').format(entry.date),
                      style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      entry.content,
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              // Favourite + delete buttons
              Column(
                children: [
                  GestureDetector(
                    onTap: onFavourite,
                    child: Icon(
                      entry.isFavourite
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: entry.isFavourite
                          ? const Color(0xFFC0445A)
                          : Colors.grey,
                      size: 22,
                    ),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: onDelete,
                    child: const Icon(
                      Icons.delete_outline,
                      color: Colors.grey,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
