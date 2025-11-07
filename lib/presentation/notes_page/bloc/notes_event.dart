part of 'notes_bloc.dart';

abstract class NotesEvent extends Equatable {
  const NotesEvent();

  @override
  List<Object?> get props => [];
}

class NotesInitialEvent extends NotesEvent {}

class AddNoteEvent extends NotesEvent {
  final String title;
  final String content;
  final String category;

  const AddNoteEvent({
    required this.title,
    required this.content,
    required this.category,
  });

  @override
  List<Object?> get props => [title, content, category];
}

class UpdateNoteEvent extends NotesEvent {
  final String noteId;
  final String title;
  final String content;
  final String category;

  const UpdateNoteEvent({
    required this.noteId,
    required this.title,
    required this.content,
    required this.category,
  });

  @override
  List<Object?> get props => [noteId, title, content, category];
}

class DeleteNoteEvent extends NotesEvent {
  final String noteId;

  const DeleteNoteEvent({required this.noteId});

  @override
  List<Object> get props => [noteId];
}



