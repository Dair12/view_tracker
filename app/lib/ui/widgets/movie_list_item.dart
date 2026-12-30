import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../data/models/library_status.dart';
import '../../data/models/movie.dart';
import '../library/library_status_icon.dart';
import '../theme/app_colors.dart';
import 'movie_poster.dart';
import 'pill.dart';
import 'rating_text.dart';

/// One movie in a feed: text on the left, poster on the right, and a thin
/// line below.
///
/// Home and Search show the overview. Library rows pass a [status] and show
/// the user's own rating and note instead.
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

  /// Library status to show next to the rating, if any.
  final LibraryStatus? status;
  final int? personalRating;
  final String? note;

  /// `true` when this movie is open in the details pane beside the list.
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final note = this.note?.trim() ?? '';

    return Semantics(
      selected: selected,
      child: Ink(
        decoration: BoxDecoration(
          color: selected ? colors.surfaceContainerHigh : null,
          border: Border(bottom: BorderSide(color: colors.outlineVariant)),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _summary(context)),
                    const SizedBox(width: 16),
                    MoviePoster(movie: movie, width: status == null ? 84 : 76),
                  ],
                ),
                if (note.isNotEmpty) _Note(text: note),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _summary(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;
    final status = this.status;
    final l10n = context.l10n;
    final overview = movie.overview.trim();
    final rating = ratingText(l10n, movie.voteAverage);
    // The row's own fill is the pill colour while it is selected.
    final pillColor = selected ? colors.surface : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          movie.releaseYear ?? l10n.unknownYear,
          style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 2),
        Text(
          movie.title,
          style: textTheme.titleMedium,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        if (status == null && overview.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            overview,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.of(context).bodyText,
            ),
          ),
        ],
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            if (status != null)
              Pill(
                label: status.label(l10n),
                icon: status.icon,
                iconColor: status.textColor(context),
                labelColor: status.textColor(context),
                color: pillColor,
              ),
            Pill.rating(
              context,
              label: status == null ? rating : l10n.tmdbRating(rating),
              color: pillColor,
            ),
            if (personalRating case final personal?)
              Pill(label: l10n.yourRating(personal), color: pillColor),
          ],
        ),
      ],
    );
  }
}

/// The user's note, attached to the movie by a curved line like a reply.
class _Note extends StatelessWidget {
  const _Note({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 7, right: 7),
            child: CustomPaint(
              size: const Size(16, 16),
              painter: _ThreadPainter(theme.colorScheme.outline),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    context.l10n.yourNote,
                    style: theme.textTheme.labelLarge,
                  ),
                ),
                Text(
                  text,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.of(context).bodyText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ThreadPainter extends CustomPainter {
  const _ThreadPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0.5, 0)
      ..lineTo(0.5, size.height - 11)
      ..quadraticBezierTo(0.5, size.height - 0.5, 11, size.height - 0.5)
      ..lineTo(size.width, size.height - 0.5);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_ThreadPainter oldDelegate) => color != oldDelegate.color;
}
