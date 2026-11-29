/// The settled positions of a swipe-to-dismiss box.
enum M3ESwipeToDismissBoxValue {
  /// Dismissed toward the reading-direction end (right in LTR, left in RTL).
  startToEnd,

  /// Dismissed toward the reading-direction start (left in LTR, right in RTL).
  endToStart,

  /// Fully visible and not dismissed.
  settled,
}
