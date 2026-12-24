import SwiftUI

extension View {
  /// Apply directly to the vertical ScrollView containing a PullingControl.
  /// iOS 18 and later use native scroll phases. On iOS 17 the control observes UIKit.
  @ViewBuilder
  public func trackPulling() -> some View {
    #if os(iOS)
    if #available(iOS 18, *) {
      modifier(PullTracking())
    } else {
      self
    }
    #else
    self
    #endif
  }
}

#if os(iOS)
extension EnvironmentValues {
  @Entry var trackedPullDistance: CGFloat? = nil
}

@available(iOS 18, *)
private struct PullTracking: ViewModifier {
  @State private var initialOverscroll: CGFloat?
  @State private var distance: CGFloat = 0

  init() {}

  func body(content: Content) -> some View {
    content
      .environment(\.trackedPullDistance, distance)
      .onScrollPhaseChange { _, phase, context in
        initialOverscroll = phase == .interacting ? Self.overscroll(context.geometry) : nil
        distance = 0
      }
      .onScrollGeometryChange(for: CGFloat.self, of: Self.overscroll) { _, overscroll in
        guard let initialOverscroll else { return }
        distance = max(0, overscroll - initialOverscroll)
      }
      .onDisappear {
        initialOverscroll = nil
        distance = 0
      }
  }

  nonisolated private static func overscroll(_ geometry: ScrollGeometry) -> CGFloat {
    max(0, PullDrag.overscroll(offsetY: geometry.contentOffset.y, adjustedTopInset: geometry.contentInsets.top))
  }
}
#endif
