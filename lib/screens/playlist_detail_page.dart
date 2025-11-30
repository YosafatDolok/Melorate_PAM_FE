import 'package:flutter/material.dart';
import 'package:melorate_project/api/api_service.dart';

class PlaylistDetailPage extends StatefulWidget {
  final int playlistId;
  final String playlistName;

  const PlaylistDetailPage({
    super.key,
    required this.playlistId,
    required this.playlistName,
  });

  @override
  State<PlaylistDetailPage> createState() => _PlaylistDetailPageState();
}

class _PlaylistDetailPageState extends State<PlaylistDetailPage> {
  late Future<Map<String, dynamic>> _playlistFuture;
  final _songIdController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadPlaylist();
  }

  void _loadPlaylist() {
    setState(() {
      _playlistFuture = _getPlaylistDetails();
    });
  }

  Future<Map<String, dynamic>> _getPlaylistDetails() async {
    final playlists = await ApiService.getPlaylists();
    final playlist = playlists.firstWhere(
      (p) => p['playlist_id'] == widget.playlistId,
      orElse: () => {},
    );
    return playlist;
  }

  Future<void> _addSong() async {
    final songId = int.tryParse(_songIdController.text.trim());
    if (songId == null) return;

    try {
      await ApiService.addSongToPlaylist(widget.playlistId, songId);
      _songIdController.clear();
      _loadPlaylist();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Song added')));
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<void> _removeSong(int songId) async {
    try {
      await ApiService.removeSongFromPlaylist(widget.playlistId, songId);
      _loadPlaylist();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Song removed')));
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error removing song: $e')));
    }
  }

  void _showAddSongDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Song by ID'),
        content: TextField(
          controller: _songIdController,
          decoration: const InputDecoration(labelText: 'Song ID'),
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(onPressed: _addSong, child: const Text('Add')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.playlistName)),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _playlistFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Playlist not found'));
          }

          final playlist = snapshot.data!;
          final songs = playlist['songs'] ?? [];

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: songs.length,
            itemBuilder: (context, index) {
              final song = songs[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const Icon(Icons.music_note),
                  title: Text(song['song_title'] ?? 'Unknown Song'),
                  subtitle: Text('Song ID: ${song['song_id']}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _removeSong(song['song_id']),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddSongDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
