import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

import '../models/note_model.dart';

part 'notes_event.dart';
part 'notes_state.dart';

class NotesBloc extends Bloc<NotesEvent, NotesState> {
  NotesBloc(NotesState initialState) : super(initialState) {
    on<NotesInitialEvent>(_onInitialize);
    on<AddNoteEvent>(_onAddNote);
    on<UpdateNoteEvent>(_onUpdateNote);
    on<DeleteNoteEvent>(_onDeleteNote);
  }

  void _onInitialize(
    NotesInitialEvent event,
    Emitter<NotesState> emit,
  ) {
    // Initialize with some sample notes
    final sampleNotes = [
      NoteModel(
        id: const Uuid().v4(),
        title: 'Welcome to Notes',
        content: 'This is your first note. You can edit or delete it.',
        category: 'General',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];
    emit(state.copyWith(notes: sampleNotes));
  }

  void _onAddNote(
    AddNoteEvent event,
    Emitter<NotesState> emit,
  ) {
    final newNote = NoteModel(
      id: const Uuid().v4(),
      title: event.title,
      content: event.content,
      category: event.category,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final updatedNotes = List<NoteModel>.from(state.notes)..add(newNote);
    emit(state.copyWith(notes: updatedNotes));
  }

  void _onUpdateNote(
    UpdateNoteEvent event,
    Emitter<NotesState> emit,
  ) {
    final updatedNotes = state.notes.map((note) {
      if (note.id == event.noteId) {
        return note.copyWith(
          title: event.title,
          content: event.content,
          category: event.category,
          updatedAt: DateTime.now(),
        );
      }
      return note;
    }).toList();

    emit(state.copyWith(notes: updatedNotes));
  }

  void _onDeleteNote(
    DeleteNoteEvent event,
    Emitter<NotesState> emit,
  ) {
    final updatedNotes = state.notes.where((note) => note.id != event.noteId).toList();
    emit(state.copyWith(notes: updatedNotes));
  }
}



