/// Where a saved movie sits in the user's personal library.
enum LibraryStatus {
  watched('watched'),
  planToWatch('plan_to_watch'),
  dropped('dropped');

  const LibraryStatus(this.dbValue);

  /// Value stored in the `library_entries.status` column.
  final String dbValue;

  static LibraryStatus fromDb(String value) =>
      values.firstWhere((status) => status.dbValue == value);
}
