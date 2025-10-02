import 'package:flutter/material.dart';
import 'film.dart';
import 'package:url_launcher/url_launcher.dart';

class FilmDetail extends StatefulWidget {
  final MovieModel movie;

  const FilmDetail({super.key, required this.movie});

  @override
  State<FilmDetail> createState() => _FilmDetailState();
}

class _FilmDetailState extends State<FilmDetail> {
  MovieModel get movie => widget.movie;

  Future<void> _openUrl(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final uri = Uri.tryParse(movie.movieUrl);
    if (uri == null) {
      messenger.showSnackBar(const SnackBar(content: Text('Invalid URL')));
      return;
    }

    final can = await canLaunchUrl(uri);
    if (can) {
      await launchUrl(uri);
    } else {
      messenger.showSnackBar(const SnackBar(content: Text('Could not open URL')));
    }
  }

  void _toggleLike() {
    setState(() {
      movie.isLiked = !movie.isLiked;
      movie.likes += movie.isLiked ? 1 : -1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(movie.title),
        actions: [
          Row(
            children: [
              IconButton(
                onPressed: _toggleLike,
                icon: Icon(
                  movie.isLiked ? Icons.favorite : Icons.favorite_border,
                  color: movie.isLiked ? Colors.red : Colors.white,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12.0),
                child: Text(movie.likes.toString()),
              )
            ],
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Hero(
              tag: movie.title,
              child: Image.network(
                movie.imgUrl,
                height: 320,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) => Container(
                  height: 320,
                  color: Colors.grey[200],
                  child: const Icon(Icons.broken_image, size: 64),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(movie.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.star, color: Colors.amber[700]),
                              const SizedBox(width: 6),
                              Text(movie.rating.toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
                            ],
                          ),
                          Text(movie.year.toString(), style: const TextStyle(color: Colors.black54)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text('Genre: ${movie.genre}', style: const TextStyle(color: Colors.black87)),
                  const SizedBox(height: 8),
                  Text('Director: ${movie.director}', style: const TextStyle(color: Colors.black87)),
                  const SizedBox(height: 12),
                  Text(movie.synopsis, style: const TextStyle(height: 1.4)),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _openUrl(context),
                      icon: const Icon(Icons.play_circle_fill),
                      label: const Text('Open wiki / more info'),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
