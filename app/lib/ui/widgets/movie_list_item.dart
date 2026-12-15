import 'package:material_ui/material_ui.dart';

import '../../data/models/library_status.dart';
import '../../data/models/movie.dart';
import '../library/library_status_icon.dart';
import 'movie_poster.dart';

class MovieListItem extends StatelessWidget {
  const MovieListItem({
    super.key,
    required this.movie,
    required this.onTap,
    this.status,
    this.personalRating,
    this.note,
    this.selected = false,
  });

  final Movie movie;
  final VoidCallback onTap;

  /// Library status to show under the rating, if any.
  final LibraryStatus? status;
  final int? personalRating;
  final String? note;

  /// `true` when this movie is open in the details pane beside the list.
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colors = theme.colorScheme;
    final status = this.status;

    return Semantics(
      selected: selected,
      child: Ink(
        color: selected ? colors.secondaryContainer : null,
        child: _content(textTheme, colors, status),
      ),
    );
  }

  Widget _content(
    TextTheme textTheme,
    ColorScheme colors,
    LibraryStatus? status,
  ) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MoviePoster(movie: movie),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.title,
                    style: textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    movie.releaseYear ?? 'Unknown year',
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.star_rounded, size: 20, color: colors.primary),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          status == null
                              ? movie.voteAverage.toStringAsFixed(1)
                              : 'TMDB rating ${movie.voteAverage.toStringAsFixed(1)}',
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelLarge,
                        ),
                      ),
                    ],
                  ),
                  if (status != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(status.icon, size: 18, color: colors.secondary),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            status.label,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelLarge?.copyWith(
                              color: colors.secondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (personalRating case final rating?) ...[
                    const SizedBox(height: 8),
                    Text('Your rating $rating/10', style: textTheme.labelLarge),
                  ],
                  if (note case final note? when note.trim().isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text('Your note', style: textTheme.labelLarge),
                    Text(note, style: textTheme.bodyMedium),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
