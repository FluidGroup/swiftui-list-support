import Foundation
import Testing
@testable import PullingControl

struct PullDragTests {
  @Test func safeAreaDoesNotCountTowardTheThreshold() {
    #expect(PullDrag.overscroll(offsetY: -59, adjustedTopInset: 59) == 0)
    #expect(PullDrag.overscroll(offsetY: -109, adjustedTopInset: 59) == 50)
  }

  @Test func layoutAndBounceCannotTriggerAPull() {
    var drag = PullDrag()
    let down = CGPoint(x: 0, y: 120)
    #expect(drag.distance(overscroll: 60, translation: down) == 0)
    drag.begin(overscroll: 0)
    #expect(drag.distance(overscroll: 50, translation: down) == 50)
    drag.end()
    #expect(drag.distance(overscroll: 70, translation: down) == 0)
  }

  @Test func onlyDownwardVerticalMotionCounts() {
    var drag = PullDrag()
    drag.begin(overscroll: 0)
    #expect(drag.distance(overscroll: 60, translation: .init(x: -100, y: 70)) == 0)
    #expect(drag.distance(overscroll: 60, translation: .init(x: 0, y: -70)) == 0)
    #expect(drag.distance(overscroll: 60, translation: .init(x: 0, y: 4)) == 4)
  }

  @Test func existingOverscrollAndContentAboveTheTopAreExcluded() {
    var drag = PullDrag()
    let down = CGPoint(x: 5, y: 150)
    drag.begin(overscroll: 60)
    #expect(drag.distance(overscroll: 70, translation: down) == 10)
    drag.end()
    drag.begin(overscroll: -100)
    #expect(drag.distance(overscroll: -20, translation: down) == 0)
    #expect(drag.distance(overscroll: 50, translation: down) == 50)
  }
}
