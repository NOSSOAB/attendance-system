/// Compile-time switch for the standalone, offline UI preview APK.
/// The production application keeps its existing API and device flows.
const bool feDemoMode = bool.fromEnvironment('FE_DEMO_MODE');
