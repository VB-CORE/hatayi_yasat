abstract interface class MapsSupport {
  Future<void> load();

  /// Whether map widgets can be built.
  bool get isAvailable;

  bool get supportsMyLocation;
}

/// Waits for the maps script without holding app startup past [timeout].
Future<bool> waitForMapsScript(
  Future<bool> loaded, {
  Duration timeout = const Duration(seconds: 5),
}) => loaded.timeout(timeout, onTimeout: () => false);
