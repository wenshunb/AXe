import Foundation
import FBControlCore
import FBSimulatorControl

struct AccessibilityPoint: Equatable {
    let x: Double
    let y: Double

    var cgPoint: CGPoint {
        CGPoint(x: x, y: y)
    }
}

// MARK: - Accessibility Fetcher
@MainActor
struct AccessibilityFetcher {
    static func fetchAccessibilityInfoJSONData(
        for simulatorUDID: String,
        point: AccessibilityPoint? = nil,
        logger: AxeLogger
    ) async throws -> Data {
        let simulatorSet = try await getSimulatorSet(deviceSetPath: nil, logger: logger, reporter: EmptyEventReporter.shared)
        
        guard let target = simulatorSet.allSimulators.first(where: { $0.udid == simulatorUDID }) else {
            throw CLIError(errorDescription: "Simulator with UDID \(simulatorUDID) not found in set.")
        }

        let options = FBAccessibilityRequestOptions(nestedFormat: true, enableLogging: true)
        let element: FBAccessibilityElement
        if let point {
            element = try await target.accessibilityElement(at: point.cgPoint)
        } else {
            element = try await target.accessibilityElementForFrontmostApplication()
        }
        defer { element.close() }

        let response = try element.serialize(with: options)
        return try serializeAccessibilityInfo(response.elements)
    }

    static func fetchAccessibilityElements(for simulatorUDID: String, logger: AxeLogger) async throws -> [AccessibilityElement] {
        let jsonData = try await fetchAccessibilityInfoJSONData(for: simulatorUDID, point: nil, logger: logger)
        let decoder = JSONDecoder()
        
        if let roots = try? decoder.decode([AccessibilityElement].self, from: jsonData) {
            return roots
        }
        
        let root = try decoder.decode(AccessibilityElement.self, from: jsonData)
        return [root]
    }

    private static func serializeAccessibilityInfo(_ accessibilityInfo: Any) throws -> Data {
        if let nsDict = accessibilityInfo as? NSDictionary {
            return try JSONSerialization.data(withJSONObject: nsDict, options: [.prettyPrinted])
        }
        if let nsArray = accessibilityInfo as? NSArray {
            return try JSONSerialization.data(withJSONObject: nsArray, options: [.prettyPrinted])
        }
        
        throw CLIError(errorDescription: "Accessibility info was not a dictionary or array as expected.")
    }
} 
