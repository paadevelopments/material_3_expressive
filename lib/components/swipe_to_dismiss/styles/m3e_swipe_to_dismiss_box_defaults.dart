/// Default values for the swipe-to-dismiss box state and widget.
abstract final class M3ESwipeToDismissBoxDefaults {
  const M3ESwipeToDismissBoxDefaults._();

  /// Default positional threshold: **56** logical pixels.
  ///
  /// The callback receives the full travel distance for parity with the
  /// official API, but the default is a constant distance rather than a
  /// fraction of the travel.
  static double positionalThreshold(double totalDistance) => 56;
}
