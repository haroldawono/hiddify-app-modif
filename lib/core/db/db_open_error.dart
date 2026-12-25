/// Whether opening SQLite failed because Dart could not resolve its bundled native library.
///
/// This is a runtime/build packaging failure, not evidence that the user's database is damaged.
bool isSqliteNativeAssetLoadError(Object error) =>
    error is ArgumentError && error.toString().contains("Couldn't resolve native function");
