/// Where a saved movie sits in the user's personal library.
enum LibraryStatus {
  watched('watched', 'Watched'),
  planToWatch('plan_to_watch', 'Plan to Watch'),
  dropped('dropped', 'Dropped');

  const LibraryStatus(this.dbValue, this.label);

  /// Value stored in the `library_entries.status` column.
  final String dbValue;

  /// Text shown in the UI.
  final String label;

  static LibraryStatus fromDb(String value) =>
      values.firstWhere((status) => status.dbValue == value);
}
