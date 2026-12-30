import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repository/movie_repository.dart';
import '../../di/providers.dart';
import 'search_state.dart';

final searchProvider = NotifierProvider<SearchNotifier, SearchState>(
  SearchNotifier.new,
);

/// Searches TMDB by title as the user types.
///
/// Debounce: every keystroke restarts a timer, so TMDB is called only
/// once the user pauses for [debounce].
class SearchNotifier extends Notifier<SearchState> {
  static const debounce = Duration(milliseconds: 350);

  Timer? _timer;

  /// Increases with every search. A response whose number is no longer the
  /// latest belongs to text the user has already changed, so it is ignored.
  int _requestId = 0;

  @override
  SearchState build() {
    ref.onDispose(() => _timer?.cancel());
    // A language change replaces the repository: translate the results.
    ref.listen(movieRepositoryProvider, (_, _) {
      _timer?.cancel();
      retry();
    });
    return const SearchState();
  }

  /// Called on every keystroke.
  void onQueryChanged(String text) {
    final query = text.trim();
    _timer?.cancel();
    _requestId++;
    if (query.isEmpty) {
      state = const SearchState();
      return;
    }
    state = SearchState(query: query, movies: state.movies, isLoading: true);
    _timer = Timer(debounce, () => _search(query));
  }

  void retry() {
    if (state.query.isNotEmpty) _search(state.query);
  }

  Future<void> _search(String query) async {
    final id = ++_requestId;
    state = SearchState(query: query, movies: state.movies, isLoading: true);
    try {
      final page = await ref.read(movieRepositoryProvider).searchMovies(query);
      if (!ref.mounted || id != _requestId) return;
      state = SearchState(query: query, movies: page.results);
    } on MovieRepositoryException catch (e) {
      if (!ref.mounted || id != _requestId) return;
      state = SearchState(query: query, movies: state.movies, error: e.message);
    }
  }
}
