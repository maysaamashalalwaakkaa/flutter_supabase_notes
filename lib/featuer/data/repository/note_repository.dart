import 'dart:typed_data';
import 'package:fielddesk/featuer/data/model/note_model.dart';
import 'package:fielddesk/services/note.dart';

class NoteRepository {
  final DateNote dataSource;

  NoteRepository({required this.dataSource});

  Future<List<NoteModel>> getAllNotes() async {
    return await dataSource.read();
  }
  Future<void> addNote(
      String title,
      String content,
      Uint8List? image,
      String? imageExt,
      ) async {
    String imagePath = '';

    if (image != null && imageExt != null) {
      imagePath = await dataSource.uploadImage(
        image,
        imageExt,
      );
    }

    try {
      await dataSource.create(title, content, imagePath);
    } catch (e) {
      if (imagePath.isNotEmpty) {
        try {
          await dataSource.deleteImage(imagePath);
        } catch (cleanupError) {
          print('Image cleanup error: $cleanupError');
        }
      }
      rethrow;
    }
  }


  Future<void> updateNote(
      String id,
      String title,
      String content,
      String oldImagePath,
      Uint8List? image,
      String? imageExt,
      ) async {
    String imagePath = oldImagePath;

    if (image != null && imageExt != null) {
      imagePath = await dataSource.uploadImage(
        image,
        imageExt,
      );
    }

    try {
      await dataSource.update(
        id,
        title,
        content,
        imagePath,
      );
    } catch (e) {
      if (imagePath != oldImagePath) {
        try {
          await dataSource.deleteImage(imagePath);
        } catch (cleanupError) {
          print('Image cleanup error: $cleanupError');
        }
      }
      rethrow;
    }

    if (oldImagePath.isNotEmpty &&
        oldImagePath != imagePath) {
      try {
        await dataSource.deleteImage(oldImagePath);
      } catch (e) {
        print('Image cleanup error: $e');
      }
    }
  }

  Future<void> deleteNote(
      String id,
      String? imagePath,
      ) async {
    await dataSource.delete(id);

    if (imagePath != null && imagePath.isNotEmpty) {
      try {
        await dataSource.deleteImage(imagePath);
      } catch (e) {
        print('Image cleanup error: $e');
      }
    }
  }
  Future<String> uploadImage(
      Uint8List file,
      String ext,
      ) async {
    return await dataSource.uploadImage(file, ext);
  }

  Future<String> getImageUrl(String imagePath) async {
    return await dataSource.getImageUrl(imagePath);
  }

  Future<void> deleteImage(String imagePath) async {
    await dataSource.deleteImage(imagePath);
  }
}