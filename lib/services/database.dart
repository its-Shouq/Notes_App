import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:notes_app/models/notes_models.dart';

class Database {
  final supabase = Supabase.instance.client;

  signUp({required String email,required String password}) async {
    await supabase.auth.signUp(email: email, password: password);
  }

  login({required String email,required String password}) async {
    await supabase.auth.signInWithPassword(email: email, password: password);
  }
Future<void> addNote({required String title, required String content}) async {
  final user = supabase.auth.currentUser;
  if (user == null) throw Exception('Not logged in');

  await supabase.from('notes').insert({
    'user_id': user.id,
    'title': title,
    'content': content,
  });
}

Future<void> updateNote({required int id, required String title, required String content}) async {
  await supabase.from('notes').update({
    'title': title,
    'content': content,
  }).eq('id', id);
}

Future<void> deleteNote({required int id}) async {
  await supabase.from('notes').delete().eq('id', id);
}

    Future<List<NoteModel>> getNotes() async {
  final user = supabase.auth.currentUser;
  if (user == null) return [];

  final data = await supabase
      .from('notes')
      .select()
      .eq('user_id', user.id)
      .order('created_at', ascending: false);

  return (data as List).map((e) => NoteModel.fromMap(e)).toList();
}

}