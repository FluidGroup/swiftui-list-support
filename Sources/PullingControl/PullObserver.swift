import SwiftUI
#if os(iOS)
import UIKit
#endif

/// Measures only the overscroll produced by the current drag.
struct PullDrag {
  private var initialOverscroll: CGFloat?

  static func overscroll(offsetY: CGFloat, adjustedTopInset: CGFloat) -> CGFloat {
    -offsetY - adjustedTopInset
  }

  mutating func begin(overscroll: CGFloat) {
    initialOverscroll = max(0, overscroll)
  }

  func distance(overscroll: CGFloat, translation: CGPoint) -> CGFloat {
    guard let initialOverscroll, translation.y > abs(translation.x) else { return 0 }
    // A layout change cannot contribute more distance than the user's finger travelled.
    return max(0, min(translation.y, overscroll - initialOverscroll))
  }

  mutating func end() {
    initialOverscroll = nil
  }
}

#if os(iOS)
/// Observe the nearest scroll view without competing with its pan gesture or replacing its delegate.
struct PullObserver: UIViewRepresentable {
  @Binding var distance: CGFloat

  init(distance: Binding<CGFloat>) {
    self._distance = distance
  }

  func makeUIView(context: Context) -> Probe {
    let probe = Probe()
    probe.isUserInteractionEnabled = false
    return probe
  }

  func updateUIView(_ probe: Probe, context: Context) {
    probe.distance = $distance
  }

  final class Probe: UIView {
    var distance: Binding<CGFloat>?
    private weak var scrollView: UIScrollView?
    private var drag = PullDrag()

    override func didMoveToWindow() {
      super.didMoveToWindow()
      var ancestor = window == nil ? nil : superview
      while let view = ancestor, !(view is UIScrollView) {
        ancestor = view.superview
      }
      let next = ancestor as? UIScrollView
      guard next !== scrollView else { return }
      scrollView?.panGestureRecognizer.removeTarget(self, action: #selector(panChanged))
      drag.end()
      scrollView = next
      next?.panGestureRecognizer.addTarget(self, action: #selector(panChanged))
    }

    @objc private func panChanged(_ pan: UIPanGestureRecognizer) {
      guard let scrollView, let distance else { return }
      let overscroll = PullDrag.overscroll(
        offsetY: scrollView.contentOffset.y,
        adjustedTopInset: scrollView.adjustedContentInset.top
      )
      let value: CGFloat
      switch pan.state {
      case .began:
        drag.begin(overscroll: overscroll)
        value = 0
      case .changed:
        value = drag.distance(
          overscroll: overscroll,
          translation: pan.translation(in: scrollView)
        )
      default:
        drag.end()
        value = 0
      }
      if distance.wrappedValue != value { distance.wrappedValue = value }
    }
  }
}
#endif
