import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';

/// Grey shapes in place of movie rows while the first page loads.
class MovieListSkeleton extends StatelessWidget {
  const MovieListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.loadingMovies,
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 6,
        itemBuilder: (_, _) => const _SkeletonRow(),
      ),
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    Widget bar(double widthFactor, double height, {double radius = 6}) =>
        FractionallySizedBox(
          widthFactor: widthFactor,
          child: Container(
            height: height,
            decoration: BoxDecoration(
              color: colors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(radius),
            ),
          ),
        );

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.outlineVariant)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  bar(0.17, 12),
                  const SizedBox(height: 9),
                  bar(0.78, 18),
                  const SizedBox(height: 9),
                  bar(1, 12),
                  const SizedBox(height: 9),
                  bar(0.88, 12),
                  const SizedBox(height: 16),
                  bar(0.24, 29, radius: 15),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Container(
              width: 84,
              height: 126,
              decoration: BoxDecoration(
                color: colors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
