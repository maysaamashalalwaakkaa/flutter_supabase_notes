part of 'note_bloc.dart';

@immutable
sealed class NoteEvent {}

class GetAllNotesEvent extends NoteEvent {}

class AddNoteEvent extends NoteEvent {
  final String title;
  final String content;
  final Uint8List? image;
  final String? imageExt;

  AddNoteEvent({
    required this.title,
    required this.content,
    this.image,
    this.imageExt,
  });
}

class UpdateNoteEvent extends NoteEvent {
  final String id;
  final String title;
  final String content;
  final String oldImagePath;
  final Uint8List? image;
  final String? imageExt;

  UpdateNoteEvent({
    required this.id,
    required this.title,
    required this.content,
    required this.oldImagePath,
    this.image,
    this.imageExt,
  });
}

class DeleteNoteEvent extends NoteEvent {
  final String id;
  final String? imagePath;

  DeleteNoteEvent({
    required this.id,
    this.imagePath,
  });
}