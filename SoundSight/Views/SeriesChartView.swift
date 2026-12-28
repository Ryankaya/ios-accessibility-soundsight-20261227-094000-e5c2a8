import SwiftUI
import Charts

struct SeriesChartView: View {
    @EnvironmentObject private var vm: ExploreViewModel
    @EnvironmentObject private var a11y: AccessibilityViewModel

    var body: some View {
        let series = vm.series
        Chart {
            ForEach(series.points) { p in
                LineMark(x: .value(series.xTitle, p.index), y: .value(series.title, p.value))
                    .interpolationMethod(.catmullRom)
                    .lineStyle(StrokeStyle(lineWidth: a11y.snapshot.increaseContrast ? 4 : 2.5))
                AreaMark(x: .value(series.xTitle, p.index), y: .value(series.title, p.value))
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(.linearGradient(colors: [.accentColor.opacity(0.3), .clear], startPoint: .top, endPoint: .bottom))
                if a11y.snapshot.differentiateWithoutColor {
                    PointMark(x: .value(series.xTitle, p.index), y: .value(series.title, p.value))
                        .symbol(.diamond).symbolSize(40)
                }
            }
            if let sel = vm.selectedPoint {
                RuleMark(x: .value("Selected", sel.index))
                    .foregroundStyle(.secondary)
                PointMark(x: .value(series.xTitle, sel.index), y: .value(series.title, sel.value))
                    .symbolSize(140)
                    .foregroundStyle(.orange)
            }
        }
        .chartXAxis {
            AxisMarks(values: .automatic(desiredCount: 6)) { v in
                AxisGridLine()
                AxisValueLabel {
                    if let i = v.as(Int.self), series.points.indices.contains(i) { Text(series.points[i].label).font(.caption2) }
                }
            }
        }
        .chartOverlay { proxy in
            GeometryReader { geo in
                Rectangle().fill(.clear).contentShape(Rectangle())
                    .gesture(DragGesture(minimumDistance: 0).onChanged { g in
                        guard let plot = proxy.plotAreaFrame as Anchor<CGRect>? else { return }
                        let origin = geo[plot].origin
                        if let x: Double = proxy.value(atX: g.location.x - origin.x) {
                            vm.select(index: Int(x.rounded()))
                        }
                    })
            }
        }
        .frame(height: 280)
        // Audio Graphs support + manual adjustable fallback
        .accessibilityChartDescriptor(SeriesDescriptor(series: series))
    }
}
