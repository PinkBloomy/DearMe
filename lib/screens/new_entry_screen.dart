import 'package:flutter/material.dart';
import 'package:dear_me/models/diary_model.dart';
import 'package:dear_me/services/diary_service.dart';
import 'package:intl/intl.dart';

class NewEntryScreen extends StatefulWidget {
  final DiaryEntry? existingEntry;
  const NewEntryScreen({super.key, this.existingEntry});

  @override
  State<NewEntryScreen> createState() => _NewEntryScreenState();
}

class _NewEntryScreenState extends State<NewEntryScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _diaryService = DiaryService();

  String _selectedMood = '';
  bool _isLoading = false;
  bool get _isEditing => widget.existingEntry != null;

  static const pink = Color(0xFFC0445A);

  final List<Map<String, dynamic>> _moods = [
    {
      'label': 'Positive',
      'icon': Icons.sentiment_very_satisfied,
      'color': Color(0xFF5CBA8A),
      'bg': Color(0xFFE8F5EE),
    },
    {
      'label': 'Neutral',
      'icon': Icons.sentiment_neutral,
      'color': Color(0xFFF5A623),
      'bg': Color(0xFFFDF3E3),
    },
    {
      'label': 'Negative',
      'icon': Icons.sentiment_very_dissatisfied,
      'color': Color(0xFFE05555),
      'bg': Color(0xFFFDE8E8),
    },
  ];

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _titleController.text = widget.existingEntry!.title;
      _contentController.text = widget.existingEntry!.content;
      _selectedMood = widget.existingEntry!.mood;
    }
  }

  Future<void> _save() async {
    if (_selectedMood.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a mood first!')),
      );
      return;
    }
    if (_contentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please write something in your entry!')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final entry = DiaryEntry(
      id: _isEditing ? widget.existingEntry!.id : '',
      title: _titleController.text.trim(),
      content: _contentController.text.trim(),
      mood: _selectedMood,
      date: _isEditing ? widget.existingEntry!.date : DateTime.now(),
      isFavourite: _isEditing ? widget.existingEntry!.isFavourite : false,
    );

    if (_isEditing) {
      await _diaryService.updateEntry(entry);
    } else {
      await _diaryService.addEntry(entry);
    }

    setState(() => _isLoading = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing ? 'Entry updated!' : 'Entry saved!'),
          backgroundColor: const Color(0xFF5CBA8A),
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDE8ED),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: pink),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isEditing ? 'Edit Entry' : 'New Entry',
          style: const TextStyle(color: pink, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Mood selector
            const Text(
              'How are you feeling?',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: pink,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: _moods.map((mood) {
                final isSelected = _selectedMood == mood['label'];
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedMood = mood['label']),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: isSelected ? mood['bg'] : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? mood['color']
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(mood['icon'], color: mood['color'], size: 28),
                          const SizedBox(height: 4),
                          Text(
                            mood['label'],
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: mood['color'],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Date display
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    color: pink,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    DateFormat('EEEE, MMM dd yyyy').format(
                      _isEditing ? widget.existingEntry!.date : DateTime.now(),
                    ),
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Title field
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                hintText: 'Entry title (optional)',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                prefixIcon: const Icon(Icons.title, color: pink),
              ),
            ),
            const SizedBox(height: 12),

            // Content field
            TextField(
              controller: _contentController,
              maxLines: 10,
              decoration: InputDecoration(
                hintText: 'Write your thoughts here...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 20),

            // Save button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: pink,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      )
                    : Text(
                        _isEditing ? 'Update Entry' : 'Save Entry',
                        style: const TextStyle(fontSize: 16),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
