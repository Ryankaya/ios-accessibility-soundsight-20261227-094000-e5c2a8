import SwiftUI
import Accessibility

/// Bridges a DataSeries to the system Audio Graphs feature (VoiceOver rotor → "Audio Graph").
struct SeriesDescriptor: AXChartDescriptorRepresentable {
    let series: DataSeries

    func makeChartDescriptor() -> AXChartDescriptor {
        let xAxis = AXNumericDataAxisDescriptor(
            title: series.xTitle,
            range: 0...Double(max(series.points.count - 1, 1)),
            gridlinePositions: []
        ) { value in
            let i = Int(value.rounded())
            return series.points.indices.contains(i) ? series.points[i].label : "\(i)"
        }
        let pad = max((series.maxValue - series.minValue) * 0.05, 0.1)
        let yAxis = AXNumericDataAxisDescriptor(
            title: series.title,
            range: (series.minValue - pad)...(series.maxValue + pad),
            gridlinePositions: []
        ) { value in series.format(value) }

        let dataSeries = AXDataSeriesDescriptor(
            name: series.title,
            isContinuous: true,
            dataPoints: series.points.map { AXDataPoint(x: Double($0.index), y: $0.value, additionalValues: [], label: $0.label) }
        )
        return AXChartDescriptor(title: series.title, summary: series.summary,
                                 xAxis: xAxis, yAxis: yAxis, additionalAxes: [], series: [dataSeries])
    }

    func updateChartDescriptor(_ descriptor: AXChartDescriptor) {
        descriptor.title = series.title
        descriptor.summary = series.summary
    }
}
