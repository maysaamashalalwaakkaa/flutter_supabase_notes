import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fielddesk/featuer/data/model/note_model.dart';
import 'package:fielddesk/featuer/data/repository/note_repository.dart';

part 'note_event.dart';
part 'note_state.dart';

class NoteBloc extends Bloc<NoteEvent, NoteState> {
  final NoteRepository repository;

  NoteBloc({required this.repository}) : super(NoteInitial()) {

    on<GetAllNotesEvent>((event, emit) async {
      emit(NoteLoading());

      try {
        final notes = await repository.getAllNotes();

        emit(GetAllNotesSuccess(notes: notes));
      } catch (e) {
        emit(NoteError(message: e.toString()));
      }
    });

    on<AddNoteEvent>((event, emit) async {
      emit(NoteLoading());

      try {
        await repository.addNote(
          event.title,
          event.content,
          event.image,
          event.imageExt,
        );

        emit(AddNoteSuccess());
        add(GetAllNotesEvent());
      } catch (e) {
        emit(NoteError(message: e.toString()));
      }
    });

    on<UpdateNoteEvent>((event, emit) async {
      emit(NoteLoading());

      try {
        await repository.updateNote(
          event.id,
          event.title,
          event.content,
          event.oldImagePath,
          event.image,
          event.imageExt,
        );

        emit(UpdateNoteSuccess());
        add(GetAllNotesEvent());
      } catch (e) {
        emit(NoteError(message: e.toString()));
      }
    });

    on<DeleteNoteEvent>((event, emit) async {
      emit(NoteLoading());

      try {
        await repository.deleteNote(
          event.id,
          event.imagePath,
        );

        emit(DeleteNoteSuccess());
        add(GetAllNotesEvent());
      } catch (e) {
        emit(NoteError(message: e.toString()));
      }
    });
  }
}