import 'package:intl/intl.dart';

import '../../l10n/l10n.dart';

/// [rating] with one decimal, e.g. "8.3" in English and "8,3" in Russian.
String ratingText(AppLocalizations l10n, double rating) =>
    NumberFormat('0.0', l10n.localeName).format(rating);
