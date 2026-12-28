import SwiftUI

struct ExploreView: View {
    @EnvironmentObject private var vm: ExploreViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Picker("Dataset", selection: Binding(get: { vm.selectedSeriesID }, set: vm.selectSeries)) {
                        ForEach(vm.seriesList) { Text($0.title).tag($0.id) }
                    }
                    .pickerStyle(.menu)

                    Text(vm.series.summary).font(.subheadline).foregroundStyle(.secondary)

                    SeriesChartView()
                        .padding(12)
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
                        .accessibilityElement(children: .contain)
                        .accessibilityAdjustableAction { dir in
                            vm.step(dir == .increment ? 1 : -1)
                        }

                    HStack {
                        Image(systemName: "scope")
                        Text(vm.selectionDescription).font(.headline)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("Selection: \(vm.selectionDescription)")

                    HStack(spacing: 12) {
                        Button { vm.step(-1) } label: { Label("Previous", systemImage: "chevron.left") }
                        Button { vm.step(1) } label: { Label("Next", systemImage: "chevron.right") }
                        Button { vm.jumpToLow() } label: { Label("Low", systemImage: "arrow.down.to.line") }
                        Button { vm.jumpToPeak() } label: { Label("Peak", systemImage: "arrow.up.to.line") }
                    }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.bordered)
                    .controlSize(.large)

                    Button {
                        vm.togglePlayback()
                    } label: {
                        Label(vm.isPlaying ? "Stop sonification" : "Play as sound", systemImage: vm.isPlaying ? "stop.fill" : "play.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .accessibilityHint("Plays the data as a rising and falling tone, left to right")
                }
                .padding()
            }
            .navigationTitle("SoundSight")
            .alert("Audio unavailable", isPresented: Binding(get: { vm.errorMessage != nil }, set: { if !$0 { vm.dismissError() } })) {
                Button("OK", role: .cancel) {}
            } message: { Text(vm.errorMessage ?? "") }
        }
        .onDisappear { vm.stopPlayback() }
    }
}
