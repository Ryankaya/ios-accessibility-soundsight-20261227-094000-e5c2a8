import SwiftUI
import Combine

struct AccessibilityRow: Identifiable {
    let id: String
    let title: String
    let detail: String
    let isOn: Bool
    let symbol: String
}

@MainActor
final class AccessibilityViewModel: ObservableObject {
    @Published private(set) var snapshot = AccessibilitySnapshot()
    private var cancellable: AnyCancellable?

    init(monitor: AccessibilityStatusMonitor = AccessibilityStatusMonitor()) {
        cancellable = monitor.publisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in self?.snapshot = $0 }
    }

    var rows: [AccessibilityRow] {
        let s = snapshot
        return [
            .init(id: "vo", title: "VoiceOver", detail: "Chart is read through the audio graph and adjustable actions.", isOn: s.voiceOver, symbol: "speaker.wave.3"),
            .init(id: "sw", title: "Switch Control", detail: "All chart actions are exposed as custom actions.", isOn: s.switchControl, symbol: "switch.2"),
            .init(id: "rm", title: "Reduce Motion", detail: "Playback cursor animation is disabled.", isOn: s.reduceMotion, symbol: "figure.walk.motion"),
            .init(id: "bt", title: "Bold Text", detail: "Labels use heavier weights.", isOn: s.boldText, symbol: "bold"),
            .init(id: "rt", title: "Reduce Transparency", detail: "Material backgrounds become solid.", isOn: s.reduceTransparency, symbol: "square.on.square"),
            .init(id: "ic", title: "Increase Contrast", detail: "Chart strokes thicken.", isOn: s.increaseContrast, symbol: "circle.lefthalf.filled"),
            .init(id: "dc", title: "Differentiate Without Color", detail: "Points gain shape markers.", isOn: s.differentiateWithoutColor, symbol: "triangle"),
            .init(id: "oo", title: "On/Off Labels", detail: "Toggles show 1/0 marks.", isOn: s.onOffLabels, symbol: "togglepower"),
            .init(id: "iv", title: "Smart Invert", detail: "Colours remain legible when inverted.", isOn: s.invertColors, symbol: "moon.circle"),
            .init(id: "cf", title: "Prefer Cross-Fade", detail: "Transitions fade instead of sliding.", isOn: s.prefersCrossFade, symbol: "rectangle.on.rectangle")
        ]
    }

    var activeCount: Int { rows.filter(\.isOn).count }
}
