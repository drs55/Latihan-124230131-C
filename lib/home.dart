import 'package:flutter/material.dart';
import 'film.dart';
import 'film_detail.dart';

class MovieSearchDelegate extends SearchDelegate<MovieModel?> {
  MovieSearchDelegate() : super(searchFieldLabel: 'Search movies...');

  List<MovieModel> _filter(String query) {
    final q = query.toLowerCase();
    return movieList.where((m) {
      return m.title.toLowerCase().contains(q) || m.genre.toLowerCase().contains(q) || m.director.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () => query = '',
        ),
    ];
  }

  @override
  Widget buildResults(BuildContext context) {
    final results = _filter(query);
    if (results.isEmpty) {
      return const Center(child: Text('No movies found'));
    }
    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final m = results[index];
        return ListTile(
          leading: Image.network(m.imgUrl, width: 56, fit: BoxFit.cover, errorBuilder: (c,e,s)=>const Icon(Icons.broken_image)),
          title: Text(m.title),
          subtitle: Text('${m.genre} • ${m.year}'),
          trailing: Text(m.rating.toString()),
          onTap: () {
            close(context, m);
            Navigator.of(context).push(MaterialPageRoute(builder: (_) => FilmDetail(movie: m)));
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final suggestions = query.isEmpty ? movieList.take(6).toList() : _filter(query);
    return ListView.builder(
      itemCount: suggestions.length,
      itemBuilder: (context, index) {
        final m = suggestions[index];
        return ListTile(
          leading: Image.network(m.imgUrl, width: 48, fit: BoxFit.cover, errorBuilder: (c,e,s)=>const Icon(Icons.broken_image)),
          title: Text(m.title),
          subtitle: Text(m.genre),
          onTap: () {
            query = m.title;
            showResults(context);
          },
        );
      },
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Movie Explorer'),
          backgroundColor: Colors.white,
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () async {
                final result = await showSearch<MovieModel?>(context: context, delegate: MovieSearchDelegate());
                if (result != null) {
                  setState(() {});
                }
              },
            ),
          ],
        ),
        body: Container(
          padding: const EdgeInsets.all(12),
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.65,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: movieList.length,
            itemBuilder: (context, index) {
              final movie = movieList[index];
              return GestureDetector(
                onTap: () async {
                  await Navigator.of(context).push(MaterialPageRoute(builder: (_) => FilmDetail(movie: movie)));
                  setState(() {});
                },
                child: Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  clipBehavior: Clip.hardEdge,
                  child: Stack(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: Hero(
                              tag: movie.title,
                              child: Image.network(
                                movie.imgUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stack) => Container(
                                  color: Colors.grey[200],
                                  child: const Icon(Icons.broken_image, size: 48),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(movie.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(Icons.star, color: Colors.amber[700], size: 14),
                                    const SizedBox(width: 4),
                                    Text(movie.rating.toString()),
                                    const Spacer(),
                                    Text(movie.year.toString()),
                                  ],
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              movie.isLiked = !movie.isLiked;
                              movie.likes += movie.isLiked ? 1 : -1;
                            });
                          },
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(color: Colors.white54, shape: BoxShape.circle),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  movie.isLiked ? Icons.favorite : Icons.favorite_border,
                                  color: movie.isLiked ? Colors.red : Colors.black87,
                                  size: 18,
                                ),
                                const SizedBox(width: 4),
                                Text(movie.likes.toString(), style: const TextStyle(fontSize: 12)),
                              ],
                            ),
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
