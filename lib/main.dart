import 'package:flutter/material.dart';
import 'screens/login.dart';
import 'screens/register.dart';
import 'screens/homepage.dart';
import 'screens/albums.dart';
import 'screens/playlist_page.dart';



void main() {
  runApp(const MelorateApp());
}

class MelorateApp extends StatelessWidget {
  const MelorateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Melorate',
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/home': (context) => const HomePage(),
        '/albums': (context) => const AlbumsPage(),
        '/playlists': (context) => const PlaylistPage(),
      },
    );
  }
}
