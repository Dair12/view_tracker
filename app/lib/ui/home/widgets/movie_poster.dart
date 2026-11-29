import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

/// Movie poster with a loading placeholder and an error/fallback image.
class MoviePoster extends StatelessWidget {
  const MoviePoster({super.key, required this.url, required this.title});

  static const double width = 80;
  static const double height = 120;

  /// Full poster URL; `null` when the movie has no poster.
  final String? url;
  final String title;

  @override
  Widget build(BuildContext context) {
    final posterUrl = url;
    return Semantics(
      label: 'Poster of $title',
      image: true,
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: width,
          height: height,
          child: posterUrl == null
              ? const _PosterFallback(icon: Icons.movie_outlined)
              : CachedNetworkImage(
                  imageUrl: posterUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, _) => const _PosterPlaceholder(),
                  errorWidget: (context, _, _) =>
                      const _PosterFallback(icon: Icons.broken_image_outlined),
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
