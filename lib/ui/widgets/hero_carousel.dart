import 'package:flutter/material.dart';
import '../../core/constants/tmdb_endpoints.dart';
import '../../core/theme/reelplay_theme.dart';
import '../../model/movie_summary.dart';
import 'tmdb_image.dart';

class HeroCarousel extends StatefulWidget {
  final List<MovieSummary> movies;
  final ValueChanged<MovieSummary> onMovieTap;

  const HeroCarousel({
    super.key,
    required this.movies,
    required this.onMovieTap,
  });

  @override
  State<HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<HeroCarousel> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final featured = widget.movies.take(5).toList();
    if (featured.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 410,
      child: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: featured.length,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemBuilder: (context, index) {
              final movie = featured[index];
              final imageUrl = TmdbEndpoints.backdropUrl(
                movie.backdropPath.isNotEmpty
                    ? movie.backdropPath
                    : movie.posterPath,
                size: 'w780',
              );

              return GestureDetector(
                onTap: () => widget.onMovieTap(movie),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    TmdbImage(imageUrl: imageUrl, fit: BoxFit.cover),
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0x660A0B0F),
                            Color(0x220A0B0F),
                            Color(0xCC0A0B0F),
                            ReelPlayTheme.background,
                          ],
                          stops: [0.0, 0.35, 0.78, 1.0],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 20,
                      right: 20,
                      bottom: 36,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: ReelPlayTheme.primaryRed,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  'NOW PLAYING',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Icon(
                                Icons.star_rounded,
                                color: ReelPlayTheme.accentGold,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                movie.voteAverage.toStringAsFixed(1),
                                style: const TextStyle(
                                  color: ReelPlayTheme.textPrimary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                movie.releaseYear,
                                style: const TextStyle(
                                  color: ReelPlayTheme.textSecondary,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            movie.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.displaySmall,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            movie.overview,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: ReelPlayTheme.textSecondary,
                                ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              ElevatedButton.icon(
                                onPressed: () => widget.onMovieTap(movie),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: ReelPlayTheme.primaryRed,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 11,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.play_arrow_rounded,
                                  size: 20,
                                ),
                                label: const Text(
                                  'Explore Movie',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(featured.length, (i) {
                final isActive = i == _currentPage;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 3.5),
                  width: isActive ? 22 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: isActive
                        ? ReelPlayTheme.primaryRed
                        : ReelPlayTheme.textMuted.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
