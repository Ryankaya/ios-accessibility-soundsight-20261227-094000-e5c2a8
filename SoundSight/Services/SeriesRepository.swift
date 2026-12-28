import Foundation

/// Supplies deterministic sample series. Production apps would swap this for a network/DB source.
protocol SeriesProviding {
    func allSeries() -> [DataSeries]
}

struct SeriesRepository: SeriesProviding {
    func allSeries() -> [DataSeries] {
        let months = ["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"]
        let hours = (0..<24).map { String(format: "%02d:00", $0) }
        let days = ["Mon","Tue","Wed","Thu","Fri","Sat","Sun"]

        func make(_ id: String, _ title: String, _ unit: String, _ x: String, _ labels: [String], _ values: [Double]) -> DataSeries {
            DataSeries(id: id, title: title, unit: unit, xTitle: x,
                       points: zip(labels, values).enumerated().map { DataPoint(index: $0.offset, label: $0.element.0, value: $0.element.1) })
        }
        let temps: [Double] = [2, 3.5, 7, 12, 17, 21, 24, 23, 18, 12, 6, 3]
        let solar: [Double] = (0..<24).map { h in max(0, 4.2 * sin((Double(h) - 6) / 12 * .pi)) }
        let steps: [Double] = [6.2, 8.9, 7.4, 10.1, 9.3, 12.8, 4.6]
        return [
            make("temp", "Average temperature", "°C", "Month", months, temps),
            make("solar", "Solar output", "kW", "Hour", hours, solar),
            make("steps", "Daily steps", "k steps", "Day", days, steps)
        ]
    }
}
