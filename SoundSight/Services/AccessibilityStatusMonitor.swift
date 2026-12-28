import UIKit
import Combine

struct AccessibilitySnapshot: Equatable {
    var voiceOver = UIAccessibility.isVoiceOverRunning
    var switchControl = UIAccessibility.isSwitchControlRunning
    var reduceMotion = UIAccessibility.isReduceMotionEnabled
    var boldText = UIAccessibility.isBoldTextEnabled
    var reduceTransparency = UIAccessibility.isReduceTransparencyEnabled
    var increaseContrast = UIAccessibility.isDarkerSystemColorsEnabled
    var differentiateWithoutColor = UIAccessibility.shouldDifferentiateWithoutColor
    var onOffLabels = UIAccessibility.isOnOffSwitchLabelsEnabled
    var invertColors = UIAccessibility.isInvertColorsEnabled
    var prefersCrossFade = UIAccessibility.prefersCrossFadeTransitions
}

/// Publishes live system accessibility settings.
final class AccessibilityStatusMonitor {
    let publisher: AnyPublisher<AccessibilitySnapshot, Never>

    init() {
        let names: [Notification.Name] = [
            UIAccessibility.voiceOverStatusDidChangeNotification,
            UIAccessibility.switchControlStatusDidChangeNotification,
            UIAccessibility.reduceMotionStatusDidChangeNotification,
            UIAccessibility.boldTextStatusDidChangeNotification,
            UIAccessibility.reduceTransparencyStatusDidChangeNotification,
            UIAccessibility.darkerSystemColorsStatusDidChangeNotification,
            UIAccessibility.differentiateWithoutColorDidChangeNotification,
            UIAccessibility.onOffSwitchLabelsDidChangeNotification,
            UIAccessibility.invertColorsStatusDidChangeNotification,
            UIAccessibility.prefersCrossFadeTransitionsStatusDidChange
        ]
        publisher = Publishers.MergeMany(names.map { NotificationCenter.default.publisher(for: $0) })
            .map { _ in AccessibilitySnapshot() }
            .prepend(AccessibilitySnapshot())
            .removeDuplicates()
            .eraseToAnyPublisher()
    }
}
