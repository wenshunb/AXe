import Foundation
import FBSimulatorControl

enum BatchPrimitive {
    case hidMergeable(AXeHIDEvent)
    case hidBarrier(AXeHIDEvent)
    case hostSleep(TimeInterval)
    case physicalTap(point: (x: Double, y: Double), preDelay: Double?, postDelay: Double?)
}

struct BatchPlan {
    let primitives: [BatchPrimitive]
}
