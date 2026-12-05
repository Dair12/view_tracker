import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/library_status.dart';
import '../../data/models/movie_detail.dart';
import '../../di/providers.dart';

final movieDetailsProvider = FutureProvider.autoDispose
    .family<MovieDetail, int>(
      (ref, movieId) =>
          ref.watch(movieRepositoryProvider).getMovieDetails(movieId),
      retry: (_, _) => null,
    );

/// The saved library status of a movie, updated live from the database;
/// `null` when the movie is not saved.
final libraryStatusProvider = StreamProvider.autoDispose
    .family<LibraryStatus?, int>(
      (ref, movieId) =>
          ref.watch(libraryRepositoryProvider).watchStatus(movieId),
      retry: (_, _) => null,
    );
