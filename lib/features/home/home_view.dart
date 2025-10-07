import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_paddings.dart';
import '../../core/models/movie_model.dart';
import '../../core/widgets/movie_card/movie_card.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final Dio _dio = Dio();
  final _storage = const FlutterSecureStorage();

  List<Movie> _movies = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchMovies();
  }

  Future<void> _fetchMovies() async {
    try {
      final token = await _storage.read(key: 'auth_token');
      if (token == null) {
        throw Exception('token_not_found'.tr());
      }

      final responses = await Future.wait([
        _dio.get('https://caseapi.servicelabs.tech/movie/list', options: Options(headers: {'Authorization': 'Bearer $token'})),
        _dio.get('https://caseapi.servicelabs.tech/movie/favorites', options: Options(headers: {'Authorization': 'Bearer $token'})),
      ]);

      final allMoviesResponse = responses[0];
      final favoriteMoviesResponse = responses[1];

      if (allMoviesResponse.statusCode == 200 && favoriteMoviesResponse.statusCode == 200) {
        final List<dynamic> favoriteMovieData = favoriteMoviesResponse.data['data'];
        final Set<String> favoriteMovieIds = favoriteMovieData.map((json) => json['id'] as String).toSet();

        final List<dynamic> allMovieData = allMoviesResponse.data['data']['movies'];

        if (mounted) {
          setState(() {
            _movies = allMovieData.map<Movie>((json) {
              final movieId = json['id'] as String;
              final String fullGenre = json['Genre'] ?? 'unknown_genre'.tr();
              final String displayGenre = fullGenre.split(',').first.trim();

              return Movie(
                id: movieId,
                title: json['Title'] ?? 'no_title'.tr(),
                imageUrl: (json['Poster'] ?? '').replaceAll('http://', 'https://'),
                rating: double.tryParse(json['imdbRating']?.toString() ?? '0.0') ?? 0.0,
                description: json['Plot'] ?? 'no_description'.tr(),
                genre: displayGenre,
                isFavorited: favoriteMovieIds.contains(movieId),
              );
            }).toList();
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'movie_load_error'.tr();
          _isLoading = false;
        });
      }
      print('Film çekme hatası: $e');
    }
  }

  Future<void> _toggleFavorite(String movieId) async {
    final movieIndex = _movies.indexWhere((movie) => movie.id == movieId);
    if (movieIndex != -1) {
      setState(() {
        _movies[movieIndex].isFavorited = !_movies[movieIndex].isFavorited;
      });
    }

    try {
      final token = await _storage.read(key: 'auth_token');
      await _dio.post(
        'https://caseapi.servicelabs.tech/movie/favorite/$movieId',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } catch (e) {
      print('Favori güncelleme hatası: $e');
      if (movieIndex != -1) {
        setState(() {
          _movies[movieIndex].isFavorited = !_movies[movieIndex].isFavorited;
        });
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    Widget content;
    if (_isLoading) {
      content = const Center(child: CircularProgressIndicator(color: AppColors.white));
    } else if (_errorMessage != null) {
      content = Center(child: Text(_errorMessage!, style: const TextStyle(color: AppColors.white)));
    } else {
      content = ListView.builder(
        padding: const EdgeInsets.fromLTRB(2, 2, 2, 100),
        itemCount: _movies.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppPaddings.page),
            child: MovieCard(
              movie: _movies[index],
              onFavoriteToggle: () {
                _toggleFavorite(_movies[index].id);
              },
            ),
          );
        },
      );
    }

    return Container(
      decoration: const BoxDecoration(
       gradient: LinearGradient(
          colors: [AppColors.darkRedGradientStart, AppColors.darkBackground],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.0, 0.3],
        ),
      ),
      child: content,
    );
  }
}