
import 'package:fielddesk/featuer/data/model/note_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import 'dart:typed_data';
class DateNote{
  final supa=Supabase.instance.client;

  Future<void> create(String title, String content, String imagePath,) async {
    await supa.from('Note').insert({
      'title': title,
      'content': content,
      'image_path': imagePath,
      'uuid': supa.auth.currentUser!.id,
    });
  }

  Future<List<NoteModel>> read() async {
    final response = await supa.from('Note').select();

    return response
        .map((json) => NoteModel.fromJson(json))
        .toList();
  }
  Future<void> update(
      String id,
      String title,
      String content,
      String imagePath,
      ) async {
    await supa.from('Note').update({
      'title': title,
      'content': content,
      'image_path': imagePath,
      'update_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', id);
  }

  Future<void> delete(String id) async {
    await supa.from('Note').delete().eq('id', id);
  }

  Future<String> uploadImage(
      Uint8List file,
      String ext,
      ) async {
    String uuid = Uuid().v4();

    String imagePath = 'public/$uuid.$ext';

    await supa.storage
        .from('Note')
        .uploadBinary(imagePath, file);

    return imagePath;
  }

  Future<String> getImageUrl(String imagePath) async {
    return await supa.storage
        .from('Note')
        .createSignedUrl(imagePath, 3600);
  }

  Future<void> deleteImage(String imagePath) async{
    await supa.storage.from('Note').remove([imagePath]);
  }

}