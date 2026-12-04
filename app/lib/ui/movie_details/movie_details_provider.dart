import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/movie_detail.dart';
import '../../di/providers.dart';

final movieDetailsProvider = FutureProvider.autoDispose
    .family<MovieDetail, int>(
      (ref, movieId) =>
          ref.watch(movieRepositoryProvider).getMovieDetails(movieId),
      retry: (_, _) => null,
    );
