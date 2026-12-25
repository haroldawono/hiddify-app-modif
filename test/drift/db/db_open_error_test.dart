import 'package:flutter_test/flutter_test.dart';
import 'package:hiddify/core/db/db_open_error.dart';

void main() {
  group('isSqliteNativeAssetLoadError', () {
    test('recognizes the missing native-asset error reported by Android', () {
      final error = ArgumentError(
        "Couldn't resolve native function 'sqlite3_temp_directory' in "
        "'package:sqlite3/src/ffi/libsqlite3.g.dart': No asset with id found. "
        'No available native assets. Attempted to fallback to process lookup. undefined symbol.',
      );

      expect(isSqliteNativeAssetLoadError(error), isTrue);
    });

    test('does not classify normal database or FFI errors as missing native assets', () {
      expect(isSqliteNativeAssetLoadError(ArgumentError('database disk image is malformed')), isFalse);
      expect(isSqliteNativeAssetLoadError(StateError("Couldn't resolve native function")), isFalse);
    });
  });
}
