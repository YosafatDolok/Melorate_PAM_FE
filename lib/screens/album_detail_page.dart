import 'package:flutter/material.dart';
import 'package:melorate_project/api/api_service.dart';
import 'package:melorate_project/screens/song_detail_page.dart'; // make sure this file exists

class AlbumDetailPage extends StatefulWidget {
  final int albumId;
  const AlbumDetailPage({super.key, required this.albumId});

  @override
  State<AlbumDetailPage> createState() => _AlbumDetailPageState();
}

class _AlbumDetailPageState extends State<AlbumDetailPage> {
  late Future<Map<String, dynamic>> _albumFuture;
  Future<List<dynamic>> _reviewsFuture = Future.value([]);

  final TextEditingController _reviewController = TextEditingController();
  int _rating = 5;

  @override
  void initState() {
    super.initState();
    _albumFuture = ApiService.getAlbumDetail(widget.albumId);
    _loadReviews();
  }

  Future<void> _loadReviews() async {
    setState(() {
      _reviewsFuture = ApiService.getReviews(albumId: widget.albumId);
    });
  }

  Future<void> _submitReview() async {
    try {
      await ApiService.addReview(
        albumId: widget.albumId,
        rating: _rating,
        reviewText: _reviewController.text.trim(),
      );
      _reviewController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Review submitted successfully')),
      );
      _loadReviews();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> _deleteReview(int reviewId) async {
    try {
      await ApiService.deleteReview(reviewId);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Review deleted')),
      );
      _loadReviews();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting review: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Album Details')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _albumFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData) {
            return const Center(child: Text('Album not found'));
          }

          final album = snapshot.data!;
          final coverUrl = album['album_cover'] != null
              ? 'http://10.0.2.2:8000/storage/${album['album_cover']}'
              : '';
          final songs = album['songs'] ?? [];

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (coverUrl.isNotEmpty)
                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        coverUrl,
                        width: 200,
                        height: 200,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.broken_image, size: 100),
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
                Text(album['album_name'] ?? '',
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text('Artist: ${album['artist']?['name'] ?? 'Unknown'}'),
                Text('Genre: ${album['genre']?['genre_name'] ?? 'Unknown'}'),
                Text('Release Date: ${album['release_date'] ?? '-'}'),
                const SizedBox(height: 20),
                const Divider(),

                const Text(
                  'Songs:',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),

                if (songs.isEmpty)
                  const Text('No songs in this album.')
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: songs.length,
                    itemBuilder: (context, index) {
                      final song = songs[index];
                      return ListTile(
                        leading: const Icon(Icons.music_note),
                        title: Text(song['song_title']),
                        subtitle: Text(
                            'Duration: ${song['duration'] ?? '-'} | Released: ${song['release_date'] ?? '-'}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.arrow_forward_ios),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    SongDetailPage(songId: song['song_id']),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),

                const SizedBox(height: 25),
                const Divider(),
                const Text(
                  'Reviews:',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),

                FutureBuilder<List<dynamic>>(
                  future: _reviewsFuture,
                  builder: (context, reviewSnap) {
                    if (reviewSnap.connectionState ==
                        ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (reviewSnap.hasError) {
                      return Text('Error: ${reviewSnap.error}');
                    } else if (!reviewSnap.hasData ||
                        reviewSnap.data!.isEmpty) {
                      return const Text('No reviews yet. Be the first!');
                    }

                    final reviews = reviewSnap.data!;
                    return Column(
                      children: reviews.map((r) {
                        final user = r['user']?['username'] ?? 'User';
                        final rating = r['rating'] ?? 0;
                        final reviewText = r['review_text'] ?? '';
                        final updatedAt = r['updated_at'] ?? '-';
                        final reviewId = r['review_id'];

                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: ListTile(
                            leading: const Icon(Icons.person),
                            title: Text(user),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: List.generate(
                                    rating,
                                    (i) => const Icon(Icons.star,
                                        color: Colors.amber, size: 18),
                                  ),
                                ),
                                if (reviewText.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4.0),
                                    child: Text(reviewText),
                                  ),
                                Text(
                                  'Last updated: $updatedAt',
                                  style: const TextStyle(
                                      fontSize: 12, color: Colors.grey),
                                ),
                              ],
                            ),
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'edit') {
                                  _reviewController.text = reviewText;
                                  setState(() => _rating = rating);
                                } else if (value == 'delete') {
                                  _deleteReview(reviewId);
                                }
                              },
                              itemBuilder: (context) => [
                                const PopupMenuItem(
                                    value: 'edit', child: Text('Edit')),
                                const PopupMenuItem(
                                    value: 'delete', child: Text('Delete')),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),

                const SizedBox(height: 30),
                const Divider(),
                const Text(
                  'Your Review:',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),

                Row(
                  children: List.generate(5, (index) {
                    return IconButton(
                      icon: Icon(
                        index < _rating ? Icons.star : Icons.star_border,
                        color: Colors.amber,
                      ),
                      onPressed: () {
                        setState(() => _rating = index + 1);
                      },
                    );
                  }),
                ),
                TextField(
                  controller: _reviewController,
                  decoration: const InputDecoration(
                    labelText: 'Write your review...',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: _submitReview,
                  child: const Text('Submit Review'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
