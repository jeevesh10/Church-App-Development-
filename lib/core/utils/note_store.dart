import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class NoteModel {
  final String id;
  final String title;
  final String content;
  final String category; // General, Sermon, Meeting, Personal, Worship
  final DateTime createdAt;
  final String? groupCode; // If set, this note belongs to a group
  final String? createdBy; // User who created the note

  NoteModel({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    required this.createdAt,
    this.groupCode,
    this.createdBy,
  });

  NoteModel copyWith({
    String? id,
    String? title,
    String? content,
    String? category,
    DateTime? createdAt,
    String? groupCode,
    String? createdBy,
  }) {
    return NoteModel(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      groupCode: groupCode ?? this.groupCode,
      createdBy: createdBy ?? this.createdBy,
    );
  }
}

class NoteStore {
  NoteStore._internal();
  static final NoteStore instance = NoteStore._internal();

  final ValueNotifier<int> notifier = ValueNotifier<int>(0);
  final List<NoteModel> _notes = [];

  List<NoteModel> get notes => List.unmodifiable(_notes);

  void initialize() {
    if (_notes.isEmpty) {
      _notes.add(
        NoteModel(
          id: const Uuid().v4(),
          title: 'Welcome',
          content: 'This is your first note.',
          category: 'General',
          createdAt: DateTime.now(),
        ),
      );
      notifier.value++;
    }
  }

  void addNote({
    required String title,
    required String content,
    required String category,
    String? groupCode,
    String? createdBy,
  }) {
    _notes.add(
      NoteModel(
        id: const Uuid().v4(),
        title: title,
        content: content,
        category: category,
        createdAt: DateTime.now(),
        groupCode: groupCode,
        createdBy: createdBy,
      ),
    );
    notifier.value++;
  }

  void updateNote({
    required String id,
    required String title,
    required String content,
    required String category,
  }) {
    final index = _notes.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notes[index] = _notes[index].copyWith(
        title: title,
        content: content,
        category: category,
      );
      notifier.value++;
    }
  }

  void deleteNote(String id) {
    _notes.removeWhere((n) => n.id == id);
    notifier.value++;
  }

  /// Returns notes visible to the user (personal + group notes they're member of)
  List<NoteModel> getVisibleNotes(String currentUser, List<String> memberGroupCodes) {
    return _notes.where((note) {
      // Personal note (no group)
      if (note.groupCode == null) return true;
      // Group note where user is a member
      return memberGroupCodes.contains(note.groupCode);
    }).toList();
  }

  /// Returns notes for a specific group
  List<NoteModel> getGroupNotes(String groupCode) {
    return _notes.where((note) => note.groupCode == groupCode).toList();
  }
}







