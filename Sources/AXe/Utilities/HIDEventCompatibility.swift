import FBSimulatorControl

typealias AXeHIDEvent = any FBSimulatorHIDEventProtocol

func composeHIDEvents(_ events: [AXeHIDEvent]) -> AXeHIDEvent {
    guard events.count != 1 else {
        return events[0]
    }
    return FBSimulatorHIDEvent.with(events: events)
}
