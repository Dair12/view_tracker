import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/library_item.dart';
import '../../data/models/library_status.dart';
import '../../data/models/movie.dart';
import '../../data/repository/library_repository.dart';
import '../../data/repository/movie_repository.dart';
import '../../di/providers.dart';
import '../movie_details/movie_details_provider.dart';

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
    final entry = ref.watch(entryProvider);

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => _closeEditor(context)),
        title: Text(
          entry.whenOrNull(
                data: (item) => item == null ? 'Add entry' : 'Edit entry',
              ) ??
              'Library entry',
        ),
      ),
      body: entry.when(
        loading: _loadingEntry,
        error: (error, _) => _LoadError(
          message: error is LibraryRepositoryException
              ? error.message
              : 'Could not load the library entry.',
          onRetry: () => ref.invalidate(entryProvider),
        ),
        data: (saved) {
          final movie = saved?.movie ?? summary;
          if (movie != null) return _EntryForm(movie: movie, saved: saved);

          final detailsProvider = movieDetailsProvider(movieId);
          return ref
              .watch(detailsProvider)
              .when(
                loading: _loadingEntry,
                error: (error, _) => _LoadError(
                  message: error is MovieRepositoryException
                      ? error.message
                      : 'Could not load the movie.',
                  onRetry: () => ref.invalidate(detailsProvider),
                ),
                data: (movie) => _EntryForm(movie: movie),
              );
        },
      ),
    );
  }
}

Widget _loadingEntry() => const Center(
  child: CircularProgressIndicator(semanticsLabel: 'Loading library entry'),
);

void _closeEditor(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go('/library');
  }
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
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(widget.movie.title, style: textTheme.headlineSmall),
                  const SizedBox(height: 24),
                  DropdownButtonFormField<LibraryStatus>(
                    decoration: const InputDecoration(labelText: 'Status'),
                    initialValue: _status,
                    isExpanded: true,
                    items: [
                      for (final status in LibraryStatus.values)
                        DropdownMenuItem(
                          value: status,
                          child: Text(status.label),
                        ),
                    ],
                    onChanged: _saving
                        ? null
                        : (status) {
                            if (status != null) {
                              setState(() => _status = status);
                            }
                          },
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Favorite'),
                    value: _favorite,
                    onChanged: _saving
                        ? null
                        : (favorite) => setState(() => _favorite = favorite),
                  ),
                  TextFormField(
                    controller: _rating,
                    enabled: !_saving,
                    decoration: const InputDecoration(
                      labelText: 'Personal rating (optional)',
                      helperText: 'Whole number from 1 to 10',
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      final input = value?.trim() ?? '';
                      if (input.isEmpty ||
                          RegExp(r'^([1-9]|10)$').hasMatch(input)) {
                        return null;
                      }
                      return 'Enter a rating from 1 to 10.';
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _note,
                    enabled: !_saving,
                    decoration: const InputDecoration(
                      labelText: 'Note (optional)',
                    ),
                    minLines: 3,
                    maxLines: 6,
                    maxLength: 500,
                    validator: (value) => (value?.length ?? 0) > 500
                        ? 'Keep the note to 500 characters.'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(_saving ? 'Saving…' : 'Save entry'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    ),
  );
}
