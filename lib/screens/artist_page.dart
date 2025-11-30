import 'package:flutter/material.dart';
import 'package:melorate_project/api/api_service.dart';

class ArtistPage extends StatefulWidget {
  final int artistId;

  const ArtistPage({super.key, required this.artistId});

  @override
  State<ArtistPage> createState() => _ArtistPageState();
}

class _ArtistPageState extends State<ArtistPage> {
  late Future<Map<String, dynamic>> _artistFuture;

  @override
  void initState() {
    super.initState();
    _artistFuture = ApiService.getArtistDetails(widget.artistId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Artist Details')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _artistFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final artist = snapshot.data!;
          final albums = artist['albums'] as List<dynamic>;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  artist['name'],
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                if (artist['bio'] != null) Text(artist['bio']),
                const SizedBox(height: 16),
                ...albums.map((album) {
                  final songs = album['songs'] as List<dynamic>;
                  return ExpansionTile(
                    title: Text(album['album_name']),
                    subtitle: Text('Released: ${album['release_date'] ?? 'Unknown'}'),
                    children: songs.map((song) {
                      return ListTile(
                        title: Text(song['song_title']),
                        subtitle: Text('Duration: ${song['duration'] ?? 'N/A'}'),
                      );
                    }).toList(),
                  );
                }).toList(),
              ],
            ),
          );
        },
      ),
    );
  }
}
