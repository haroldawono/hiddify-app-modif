class ZephyrFlags {
  ZephyrFlags._();

  /// When true, Hiddify's original routes and screens remain reachable.
  /// Default: false — Zéphyr screens replace Hiddify entirely.
  static bool get expertMode => false;

  /// Whether Zéphyr branding is active.
  static const bool zephyrBranding = true;

  /// Use local simulated services until the remote backend is available.
  static const bool useMockServices = false;
}
