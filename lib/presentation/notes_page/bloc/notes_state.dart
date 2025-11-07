part of 'notes_bloc.dart';

class NotesState extends Equatable {
  final List<NoteModel> notes;
  final bool isLoading;

  const NotesState({
    this.notes = const [],
    this.isLoading = false,
  });

  NotesState copyWith({
    List<NoteModel>? notes,
    bool? isLoading,
  }) {
    return NotesState(
      notes: notes ?? this.notes,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object> get props => [notes, isLoading];
}



