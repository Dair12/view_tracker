import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/movie.dart';

/// Movie poster with a loading placeholder and an error/fallback image.
class MoviePoster extends StatelessWidget {
  const MoviePoster({super.key, required this.movie, this.width = 80});

  final Movie movie;
  final double width;

  @override
  Widget build(BuildContext context) {
    final posterUrl = movie.posterUrl;
    return Semantics(
      label: 'Poster of ${movie.title}',
      image: true,
      excludeSemantics: true,
      child: Hero(
        tag: 'movie-poster-${movie.id}',
        child: SizedBox(
          width: width,
          child: AspectRatio(
            aspectRatio: 2 / 3,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: posterUrl == null
                  ? const _PosterFallback(icon: Icons.movie_outlined)
                  : CachedNetworkImage(
                      imageUrl: posterUrl,
                      fit: BoxFit.cover,
                      placeholder: (_, _) => const _PosterPlaceholder(),
                      errorWidget: (_, _, _) => const _PosterFallback(
                        icon: Icons.broken_image_outlined,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PosterPlaceholder extends StatelessWidget {
  const _PosterPlaceholder();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Center(
        child: SizedBox.square(
          dimension: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }
}

class _PosterFallback extends StatelessWidget {
  const _PosterFallback({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Center(child: Icon(icon, color: colors.onSurfaceVariant)),
    );
  }
}
