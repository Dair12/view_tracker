import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../data/models/library_item.dart';
import '../../data/models/library_status.dart';
import '../../data/models/movie.dart';
import '../../data/repository/library_repository.dart';
import '../../data/repository/movie_repository.dart';
import '../../di/providers.dart';
import '../movie_details/movie_details_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/message_view.dart';
import '../widgets/movie_poster.dart';
import 'library_status_selector.dart';

final _entryForEditingProvider = FutureProvider.autoDispose
    .family<LibraryItem?, int>(
      (ref, movieId) => ref.watch(libraryRepositoryProvider).getEntry(movieId),
      retry: (_, _) => null,
    );

class EditLibraryEntryScreen extends ConsumerWidget {
  const EditLibraryEntryScreen({
    super.key,
    required this.movieId,
    this.summary,
  });

  final int movieId;
  final Movie? summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entryProvider = _entryForEditingProvider(movieId);

    return ref
        .watch(entryProvider)
        .when(
          loading: () => const _LoadingEntry(),
          error: (error, _) => _EditorScaffold(
            title: context.l10n.libraryEntry,
            body: MessageView.error(
              title: error is LibraryRepositoryException
                  ? error.message
                  : context.l10n.errorLoadEntry,
              onRetry: () => ref.invalidate(entryProvider),
            ),
          ),
          data: (saved) {
            final movie = saved?.movie ?? summary;
            if (movie != null) return _EntryForm(movie: movie, saved: saved);

            final detailsProvider = movieDetailsProvider(movieId);
            return ref
                .watch(detailsProvider)
                .when(
                  // A language change loads the movie again; keep the draft.
                  skipLoadingOnReload: true,
                  skipError: true,
                  loading: () => const _LoadingEntry(),
                  error: (error, _) => _EditorScaffold(
                    title: context.l10n.addEntry,
                    body: MessageView.error(
                      title: error is MovieRepositoryException
                          ? error.message
                          : context.l10n.errorLoadMovie,
                      onRetry: () => ref.invalidate(detailsProvider),
                    ),
                  ),
                  data: (movie) => _EntryForm(movie: movie),
                );
          },
        );
  }
}

class _LoadingEntry extends StatelessWidget {
  const _LoadingEntry();

  @override
  Widget build(BuildContext context) => _EditorScaffold(
    title: context.l10n.libraryEntry,
    body: Center(
      child: CircularProgressIndicator(
        semanticsLabel: context.l10n.loadingLibraryEntry,
      ),
    ),
  );
}

void _closeEditor(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go('/library');
  }
}

/// App bar with Back, the [title] and, once the form is ready, Save.
class _EditorScaffold extends StatelessWidget {
  const _EditorScaffold({required this.title, required this.body, this.action});

  final String title;
  final Widget body;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      titleSpacing: 4,
      leading: BackButton(onPressed: () => _closeEditor(context)),
      title: Text(title),
      actions: [
        if (action case final action?)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            // The app bar has a fixed height, so its button stops growing.
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: action,
            ),
          ),
      ],
    ),
    body: body,
  );
}

class _EntryForm extends ConsumerStatefulWidget {
  const _EntryForm({required this.movie, this.saved});

  final Movie movie;
  final LibraryItem? saved;

  @override
  ConsumerState<_EntryForm> createState() => _EntryFormState();
}

class _EntryFormState extends ConsumerState<_EntryForm> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _rating;
  late final TextEditingController _note;
  late LibraryStatus _status;
  late bool _favorite;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final saved = widget.saved;
    _status = saved?.status ?? LibraryStatus.planToWatch;
    _favorite = saved?.favorite ?? false;
    _rating = TextEditingController(text: saved?.personalRating?.toString());
    _note = TextEditingController(text: saved?.note);
  }

  @override
  void dispose() {
    _rating.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(libraryRepositoryProvider)
          .saveEntry(
            widget.movie,
            _status,
            favorite: _favorite,
            personalRating: int.tryParse(_rating.text.trim()),
            note: _note.text,
          );
      if (mounted) _closeEditor(context);
    } on LibraryRepositoryException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    return _EditorScaffold(
      title: widget.saved == null ? l10n.addEntry : l10n.editEntry,
      action: FilledButton(
        onPressed: _saving ? null : _save,
        child: Text(_saving ? l10n.saving : l10n.saveEntry),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _MovieHeader(movie: widget.movie),
                    const SizedBox(height: 20),
                    Text(l10n.status, style: textTheme.titleSmall),
                    const SizedBox(height: 8),
                    LibraryStatusSelector(
                      selected: _status,
                      onSelected: _saving
                          ? null
                          : (status) => setState(() => _status = status),
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: Icon(
                        _favorite ? Icons.favorite : Icons.favorite_border,
                        color: _favorite ? AppColors.of(context).accent : null,
                      ),
                      title: Text(l10n.favorite),
                      value: _favorite,
                      onChanged: _saving
                          ? null
                          : (favorite) => setState(() => _favorite = favorite),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _rating,
                      enabled: !_saving,
                      decoration: InputDecoration(
                        labelText: l10n.personalRating,
                        helperText: l10n.personalRatingHint,
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        final input = value?.trim() ?? '';
                        if (input.isEmpty ||
                            RegExp(r'^([1-9]|10)$').hasMatch(input)) {
                          return null;
                        }
                        return l10n.errorRatingRange;
                      },
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _note,
                      enabled: !_saving,
                      decoration: InputDecoration(labelText: l10n.noteOptional),
                      minLines: 4,
                      maxLines: 8,
                      maxLength: 500,
                      validator: (value) => (value?.length ?? 0) > 500
                          ? l10n.errorNoteTooLong
                          : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MovieHeader extends StatelessWidget {
  const _MovieHeader({required this.movie});

  final Movie movie;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        MoviePoster(movie: movie, width: 48),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(movie.title, style: theme.textTheme.titleLarge),
              Text(
                movie.releaseYear ?? context.l10n.unknownYear,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
