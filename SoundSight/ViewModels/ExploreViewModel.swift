import SwiftUI
import Combine

@MainActor
final class ExploreViewModel: ObservableObject {
    @Published private(set) var seriesList: [DataSeries]
    @Published var selectedSeriesID: String
    @Published var selectedIndex: Int?
    @Published var settings = SonificationSettings()
    @Published private(set) var isPlaying = false
    @Published private(set) var errorMessage: String?

    private let engine = SonificationEngine()
    private var playTask: Task<Void, Never>?
    private let haptics = UISelectionFeedbackGenerator()

    init(provider: SeriesProviding = SeriesRepository()) {
        let all = provider.allSeries()
        seriesList = all
        selectedSeriesID = all.first?.id ?? ""
    }

    var series: DataSeries { seriesList.first { $0.id == selectedSeriesID } ?? seriesList[0] }
    var selectedPoint: DataPoint? { selectedIndex.flatMap { series.points.indices.contains($0) ? series.points[$0] : nil } }

    var selectionDescription: String {
        guard let p = selectedPoint else { return "No point selected. Drag across the chart or swipe up and down to explore." }
        return "\(p.label): \(series.format(p.value))"
    }

    func selectSeries(_ id: String) {
        stopPlayback()
        selectedSeriesID = id
        selectedIndex = nil
        announce(series.summary)
    }

    // MARK: Exploration

    func select(index: Int, sound: Bool = true) {
        guard series.points.indices.contains(index), index != selectedIndex else { return }
        selectedIndex = index
        haptics.selectionChanged()
        if sound { blip(series.points[index]) }
        if settings.speakOnScrub, UIAccessibility.isVoiceOverRunning { announce(selectionDescription) }
    }

    func step(_ delta: Int) {
        let next = min(max((selectedIndex ?? (delta > 0 ? -1 : series.points.count)) + delta, 0), series.points.count - 1)
        select(index: next)
    }

    func jumpToPeak() { if let p = series.peak { select(index: p.index) } }
    func jumpToLow() { if let p = series.low { select(index: p.index) } }

    // MARK: Sonification

    private func tone(for p: DataPoint) -> (Double, Float) {
        let f = SonificationEngine.frequency(for: series.normalised(p.value), settings: settings)
        let count = max(series.points.count - 1, 1)
        let pan = settings.stereoPanning ? Float(Double(p.index) / Double(count) * 2 - 1) : 0
        return (f, pan)
    }

    private func blip(_ p: DataPoint) {
        guard !isPlaying else { return }
        Task { @MainActor in
            do {
                try engine.start()
                let (f, pan) = tone(for: p)
                engine.setTone(frequency: f, amplitude: 0.25, pan: pan)
                try? await Task.sleep(nanoseconds: UInt64(settings.noteDuration * 1_000_000_000))
                if !isPlaying { engine.silence() }
            } catch { errorMessage = error.localizedDescription }
        }
    }

    func togglePlayback() { isPlaying ? stopPlayback() : play() }

    func play() {
        stopPlayback()
        do { try engine.start() } catch { errorMessage = error.localizedDescription; return }
        isPlaying = true
        let points = series.points
        playTask = Task { [weak self] in
            for p in points {
                guard let self, !Task.isCancelled else { break }
                self.selectedIndex = p.index
                let (f, pan) = self.tone(for: p)
                self.engine.setTone(frequency: f, amplitude: 0.25, pan: pan)
                try? await Task.sleep(nanoseconds: UInt64(self.settings.noteDuration * 1_000_000_000))
            }
            self?.finishPlayback()
        }
    }

    func stopPlayback() {
        playTask?.cancel()
        playTask = nil
        if isPlaying { finishPlayback() }
    }

    private func finishPlayback() {
        engine.silence()
        isPlaying = false
    }

    func dismissError() { errorMessage = nil }

    func announce(_ text: String) {
        UIAccessibility.post(notification: .announcement, argument: text)
    }
}
