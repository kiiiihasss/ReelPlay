import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/category_movies/category_movies_state.dart';
import '../../bloc/home/home_cubit.dart';
import '../../bloc/home/home_state.dart';
import '../../core/theme/reelplay_theme.dart';
import '../../model/movie_summary.dart';
import '../widgets/error_view.dart';
import '../widgets/hero_carousel.dart';
import '../widgets/movie_poster_card.dart';
import '../widgets/shimmer_loading.dart';
import 'category_movies_screen.dart';
import 'movie_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback? onSearchTap;

  const HomeScreen({super.key, this.onSearchTap});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          if (state.status == HomeStatus.initial ||
              state.status == HomeStatus.loading) {
            return const HomeShimmerLoading();
          }

          if (state.status == HomeStatus.error) {
            return ErrorView(
              message: state.errorMessage ?? 'Unable to load movies.',
              onRetry: () => context.read<HomeCubit>().loadHome(),
            );
          }

          return RefreshIndicator(
            color: ReelPlayTheme.primaryRed,
            backgroundColor: ReelPlayTheme.surfaceElevated,
            onRefresh: () => context.read<HomeCubit>().loadHome(),
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  floating: true,
                  snap: true,
                  backgroundColor: ReelPlayTheme.background.withValues(
                    alpha: 0.85,
                  ),
                  title: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: ReelPlayTheme.primaryRed,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'ReelPlay',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 22,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    if (onSearchTap != null)
                      IconButton(
                        tooltip: 'Search Movies',
                        onPressed: onSearchTap,
                        icon: const Icon(Icons.search_rounded),
                      ),
                  ],
                ),
                SliverToBoxAdapter(
                  child: HeroCarousel(
                    movies: state.nowPlaying,
                    onMovieTap: (movie) => _openDetail(context, movie),
                  ),
                ),
                if (state.genres.isNotEmpty)
                  SliverToBoxAdapter(
                    child: _GenreBar(state: state),
                  ),
                if (state.selectedGenreId != null)
                  SliverToBoxAdapter(
                    child: _SelectedGenreSection(
                      state: state,
                      onMovieTap: (movie) => _openDetail(context, movie),
                    ),
                  ),
                SliverToBoxAdapter(
                  child: _MovieSection(
                    title: 'Now Playing',
                    movies: state.nowPlaying,
                    onMovieTap: (movie) => _openDetail(context, movie),
                    onSeeAll: () => _openCategory(
                      context,
                      'Now Playing',
                      MovieCategory.nowPlaying,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: _MovieSection(
                    title: 'Popular',
                    movies: state.popular,
                    onMovieTap: (movie) => _openDetail(context, movie),
                    onSeeAll: () => _openCategory(
                      context,
                      'Popular',
                      MovieCategory.popular,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: _MovieSection(
                    title: 'Top Rated',
                    movies: state.topRated,
                    onMovieTap: (movie) => _openDetail(context, movie),
                    onSeeAll: () => _openCategory(
                      context,
                      'Top Rated',
                      MovieCategory.topRated,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: _MovieSection(
                    title: 'Upcoming',
                    movies: state.upcoming,
                    onMovieTap: (movie) => _openDetail(context, movie),
                    onSeeAll: () => _openCategory(
                      context,
                      'Upcoming',
                      MovieCategory.upcoming,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 32)),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openDetail(BuildContext context, MovieSummary movie) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MovieDetailScreen(
          movieId: movie.id,
          initialTitle: movie.title,
        ),
      ),
    );
  }

  void _openCategory(
    BuildContext context,
    String title,
    MovieCategory category, {
    int? genreId,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CategoryMoviesScreen(
          title: title,
          category: category,
          genreId: genreId,
        ),
      ),
    );
  }
}

class _GenreBar extends StatelessWidget {
  final HomeState state;

  const _GenreBar({required this.state});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: SizedBox(
        height: 40,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: state.genres.length + 1,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            if (index == 0) {
              final isSelected = state.selectedGenreId == null;
              return ChoiceChip(
                label: const Text('All'),
                selected: isSelected,
                onSelected: (_) => context.read<HomeCubit>().selectGenre(null),
              );
            }
            final genre = state.genres[index - 1];
            final isSelected = state.selectedGenreId == genre.id;
            return ChoiceChip(
              label: Text(genre.name),
              selected: isSelected,
              onSelected: (_) =>
                  context.read<HomeCubit>().selectGenre(genre.id),
            );
          },
        ),
      ),
    );
  }
}

class _SelectedGenreSection extends StatelessWidget {
  final HomeState state;
  final ValueChanged<MovieSummary> onMovieTap;

  const _SelectedGenreSection({
    required this.state,
    required this.onMovieTap,
  });

  @override
  Widget build(BuildContext context) {
    final genre = state.genres
        .where((g) => g.id == state.selectedGenreId)
        .firstOrNull;
    final genreName = genre?.name ?? 'Selected Genre';

    if (state.isLoadingGenre) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 28),
        child: Center(
          child: CircularProgressIndicator(color: ReelPlayTheme.primaryRed),
        ),
      );
    }

    return _MovieSection(
      title: '$genreName Picks',
      movies: state.genreMovies,
      onMovieTap: onMovieTap,
      onSeeAll: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CategoryMoviesScreen(
            title: genreName,
            category: MovieCategory.genre,
            genreId: state.selectedGenreId,
          ),
        ),
      ),
    );
  }
}

class _MovieSection extends StatelessWidget {
  final String title;
  final List<MovieSummary> movies;
  final ValueChanged<MovieSummary> onMovieTap;
  final VoidCallback onSeeAll;

  const _MovieSection({
    required this.title,
    required this.movies,
    required this.onMovieTap,
    required this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    if (movies.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleLarge),
                TextButton(
                  onPressed: onSeeAll,
                  child: const Text(
                    'See All',
                    style: TextStyle(
                      color: ReelPlayTheme.primaryRed,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 256,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: movies.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final movie = movies[index];
                return MoviePosterCard(
                  movie: movie,
                  onTap: () => onMovieTap(movie),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
