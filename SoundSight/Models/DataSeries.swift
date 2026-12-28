import Foundation

struct DataPoint: Identifiable, Hashable {
    let index: Int
    let label: String
    let value: Double
    var id: Int { index }
}

struct DataSeries: Identifiable, Hashable {
    let id: String
    let title: String
    let unit: String
    let xTitle: String
    let points: [DataPoint]

    var minValue: Double { points.map(\.value).min() ?? 0 }
    var maxValue: Double { points.map(\.value).max() ?? 1 }
    var average: Double { points.isEmpty ? 0 : points.map(\.value).reduce(0, +) / Double(points.count) }
    var peak: DataPoint? { points.max { $0.value < $1.value } }
    var low: DataPoint? { points.min { $0.value < $1.value } }

    /// Normalised 0...1 position of a value within the series range.
    func normalised(_ v: Double) -> Double {
        let span = maxValue - minValue
        return span == 0 ? 0.5 : (v - minValue) / span
    }

    func format(_ v: Double) -> String {
        String(format: "%.1f %@", v, unit)
    }

    /// Spoken, one-sentence description of the whole trend.
    var summary: String {
        guard let first = points.first, let last = points.last, let peak, let low else { return "No data." }
        let direction = last.value > first.value ? "rises" : (last.value < first.value ? "falls" : "stays level")
        return "\(title) \(direction) from \(format(first.value)) to \(format(last.value)). Peak \(format(peak.value)) at \(peak.label), low \(format(low.value)) at \(low.label)."
    }
}

struct SonificationSettings: Equatable {
    var lowFrequency: Double = 220
    var highFrequency: Double = 880
    var noteDuration: Double = 0.18
    var stereoPanning: Bool = true
    var speakOnScrub: Bool = true
}
