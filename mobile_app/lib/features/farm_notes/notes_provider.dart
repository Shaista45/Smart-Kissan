import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/services/api_service.dart';

class FarmNote {
  final String id;
  final String title;
  final String date;
  final String section;
  final String body;
  final List<String> tags;
  final bool hasPhoto;

  const FarmNote({
    required this.id,
    required this.title,
    required this.date,
    required this.section,
    required this.body,
    required this.tags,
    this.hasPhoto = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'date': date,
    'section': section,
    'body': body,
    'tags': tags,
    'hasPhoto': hasPhoto,
  };

  factory FarmNote.fromJson(Map<String, dynamic> json) => FarmNote(
    id: (json['id'] ?? '').toString(),
    title: (json['title'] ?? 'Field Observation').toString(),
    date: (json['date'] ?? '').toString(),
    section: (json['section'] ?? 'Section A-2').toString(),
    body: (json['body'] ?? '').toString(),
    tags: List<String>.from(json['tags'] as List<dynamic>? ?? const []),
    hasPhoto:
        (json['hasPhoto'] as bool?) ?? (json['has_photo'] as bool?) ?? false,
  );
}

class NotesProvider extends ChangeNotifier {
  static const String _storageKey = 'farm_notes_v1';

  final ApiService _apiService;

  NotesProvider({ApiService? apiService})
    : _apiService = apiService ?? ApiService();

  static const List<FarmNote> _defaultNotes = [
    FarmNote(
      id: 'note_1',
      title: 'Fertilizer Application',
      date: 'MAY 14, 2026',
      section: 'Section A-2',
      body:
          'Applied Urea to the north section of the Maize field. Soil moisture was optimal.',
      tags: ['MAIZE', 'FERTILIZE', 'SECTION A-2'],
    ),
    FarmNote(
      id: 'note_2',
      title: 'Irrigation Schedule',
      date: 'MAY 11, 2026',
      section: 'East Patch',
      body:
          'Evening irrigation completed for Sorghum patch. Next cycle scheduled soon.',
      tags: ['SORGHUM', 'IRRIGATION', 'EAST PATCH'],
    ),
    FarmNote(
      id: 'note_3',
      title: 'Pest Observation',
      date: 'MAY 08, 2026',
      section: 'Section B',
      body:
          'Spotted some aphids on the younger plants. Need to monitor over the next 48 hours.',
      tags: ['MAIZE', 'PEST', 'SECTION B'],
    ),
  ];

  final List<FarmNote> _notes = List<FarmNote>.from(_defaultNotes);
  bool _loaded = false;

  List<FarmNote> get notes => List.unmodifiable(_notes);
  bool get isLoaded => _loaded;

  Future<void> loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw) as List<dynamic>;
      _notes
        ..clear()
        ..addAll(
          decoded.map(
            (item) => FarmNote.fromJson(item as Map<String, dynamic>),
          ),
        );
    }

    final userId = await _apiService.getSavedUserId();
    final isAuthed = await _apiService.hasAuthenticatedSession();
    if (isAuthed && userId != null) {
      final remote = await _apiService.fetchNotes(userId: userId);
      if (remote != null && remote.isNotEmpty) {
        _notes
          ..clear()
          ..addAll(remote.map(FarmNote.fromJson));
        await _persist();
      }
    }

    _loaded = true;
    notifyListeners();
  }

  List<FarmNote> searchNotes(String query) {
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) {
      return notes;
    }
    return _notes.where((note) {
      return note.title.toLowerCase().contains(trimmed) ||
          note.body.toLowerCase().contains(trimmed) ||
          note.section.toLowerCase().contains(trimmed) ||
          note.tags.any((t) => t.toLowerCase().contains(trimmed));
    }).toList();
  }

  Future<void> addNote({
    required String title,
    required String section,
    required String body,
    required List<String> tags,
    bool hasPhoto = false,
  }) async {
    final now = DateTime.now();
    const months = [
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC',
    ];
    final formattedDate =
        '${months[now.month - 1]} ${now.day.toString().padLeft(2, '0')}, ${now.year}';

    final resolvedTitle = title.trim().isEmpty
        ? 'Field Observation'
        : title.trim();
    final resolvedBody = body.trim().isEmpty
        ? 'Logged field inspection in $section.'
        : body.trim();
    final resolvedTags = tags.isEmpty ? [section.toUpperCase()] : tags;

    var note = FarmNote(
      id: 'note_${now.microsecondsSinceEpoch}',
      title: resolvedTitle,
      date: formattedDate,
      section: section,
      body: resolvedBody,
      tags: resolvedTags,
      hasPhoto: hasPhoto,
    );

    _notes.insert(0, note);
    notifyListeners();
    await _persist();

    final userId = await _apiService.getSavedUserId();
    final isAuthed = await _apiService.hasAuthenticatedSession();
    if (isAuthed && userId != null) {
      final remoteNote = await _apiService.createNote(
        userId: userId,
        title: resolvedTitle,
        section: section,
        body: resolvedBody,
        tags: resolvedTags,
        hasPhoto: hasPhoto,
        date: formattedDate,
      );
      if (remoteNote != null) {
        final idx = _notes.indexWhere((n) => n.id == note.id);
        if (idx != -1) {
          _notes[idx] = FarmNote.fromJson(remoteNote);
          notifyListeners();
          await _persist();
        }
      }
    }
  }

  Future<void> deleteNote(String id) async {
    _notes.removeWhere((note) => note.id == id);
    notifyListeners();
    await _persist();

    if (await _apiService.hasAuthenticatedSession() &&
        !id.startsWith('note_')) {
      await _apiService.deleteNote(id);
    }
  }

  Future<void> updateNote({
    required String id,
    required String title,
    required String section,
    required String body,
    required List<String> tags,
    bool? hasPhoto,
  }) async {
    final index = _notes.indexWhere((note) => note.id == id);
    if (index == -1) return;

    final existing = _notes[index];
    final updatedTitle = title.trim().isEmpty ? existing.title : title.trim();
    final updatedBody = body.trim().isEmpty ? existing.body : body.trim();
    final updatedTags = tags.isEmpty ? [section.toUpperCase()] : tags;
    final updatedHasPhoto = hasPhoto ?? existing.hasPhoto;

    _notes[index] = FarmNote(
      id: existing.id,
      title: updatedTitle,
      date: existing.date,
      section: section,
      body: updatedBody,
      tags: updatedTags,
      hasPhoto: updatedHasPhoto,
    );
    notifyListeners();
    await _persist();

    if (await _apiService.hasAuthenticatedSession() &&
        !id.startsWith('note_')) {
      await _apiService.updateNote(
        noteId: id,
        title: updatedTitle,
        section: section,
        body: updatedBody,
        tags: updatedTags,
        hasPhoto: updatedHasPhoto,
      );
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_notes.map((n) => n.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }
}
