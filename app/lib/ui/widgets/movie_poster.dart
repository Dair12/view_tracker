import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../data/models/movie.dart';

/// Movie poster with a loading placeholder and an error/fallback image.
class MoviePoster extends StatelessWidget {
  const MoviePoster({super.key, required this.movie, this.width = 84});

  final Movie movie;
  final double width;

  @override
  Widget build(BuildContext context) {
    final posterUrl = movie.posterUrl;
    return Semantics(
      label: context.l10n.posterOf(movie.title),
      image: true,
      excludeSemantics: true,
      child: Hero(
        tag: 'movie-poster-${movie.id}',
        child: SizedBox(
          width: width,
          child: AspectRatio(
            aspectRatio: 2 / 3,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: posterUrl == null
                  ? const _PosterFallback(icon: Icons.movie_outlined)
                  : CachedNetworkImage(
                      imageUrl: posterUrl,
                      fit: BoxFit.cover,
                      placeholder: (_, _) => const _PosterFallback(),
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

/// Plain box shown while the poster loads, with an [icon] when there is no
/// poster to show.
class _PosterFallback extends StatelessWidget {
  const _PosterFallback({this.icon});

  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
        // Keeps the box visible on a selected row, which has the same fill.
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Center(
        child: icon == null ? null : Icon(icon, color: colors.onSurfaceVariant),
      ),
    );
  }
}
