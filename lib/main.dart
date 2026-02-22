import 'package:flutter/material.dart';
import 'package:notes_app/screens/login.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: "https://eydpxxterqalqbqnsdzk.supabase.co",
    anonKey: "sb_publishable_xi3R7EuLx3LuVGyiDKUKGw_vNB1i8Ot",
  );

  runApp(MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LoginScreen(),
    );
  }
}
