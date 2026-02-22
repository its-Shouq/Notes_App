import 'package:flutter/material.dart';
import 'package:notes_app/extention/nav.dart';
import 'package:notes_app/models/notes_models.dart';
import 'package:notes_app/screens/add_notes.dart';
import 'package:notes_app/screens/login.dart';
import 'package:notes_app/screens/notes_details.dart';
import 'package:notes_app/services/database.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NotesListScreen extends StatefulWidget {
  const NotesListScreen({super.key});

  @override
  State<NotesListScreen> createState() => _NotesListScreenState();
}

class _NotesListScreenState extends State<NotesListScreen> {
  late Future<List<NoteModel>> _notesFuture;

  @override
  void initState() {
    super.initState();
    _notesFuture = Database().getNotes();
  }

  void _refresh() {
    setState(() {
      _notesFuture = Database().getNotes();
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Notes'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refresh),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await Supabase.instance.client.auth.signOut();
              context.pushAndClear(const LoginScreen());
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddNotesScreen()),
          );

          if (result == true) {
            _refresh();
          }
        },
        child: const Icon(Icons.add),
      ),
      body: user == null
          ? const Center(child: Text('Not logged in'))
          : FutureBuilder<List<NoteModel>>(
              future: _notesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                final notes = snapshot.data ?? [];

                if (notes.isEmpty) {
                  return const Center(
                    child: Text('No notes yet. Tap + to add.'),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: notes.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final note = notes[index];

                    return Card(
                      child: ListTile(
                        title: Text(note.title),
                        subtitle: Text(note.content),
                        onTap: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => NotesDetailsScreen(note: note),
                            ),
                          );

                          if (result == true) {
                            _refresh();
                          }
                        },
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
