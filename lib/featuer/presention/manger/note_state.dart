part of 'note_bloc.dart';

@immutable
sealed class NoteState {}

class NoteInitial extends NoteState {}

class NoteLoading extends NoteState {}

class GetAllNotesSuccess extends NoteState {
  final List<NoteModel> notes;

  GetAllNotesSuccess({required this.notes});
}

class AddNoteSuccess extends NoteState {}

class UpdateNoteSuccess extends NoteState {}

class DeleteNoteSuccess extends NoteState {}

class NoteError extends NoteState {
  final String message;

  NoteError({required this.message});
}