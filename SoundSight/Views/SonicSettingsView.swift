import SwiftUI

struct SonicSettingsView: View {
    @EnvironmentObject private var vm: ExploreViewModel

    var body: some View {
        NavigationStack {
            Form {
                Section("Pitch range") {
                    LabeledSlider(title: "Lowest", value: $vm.settings.lowFrequency, range: 110...440, unit: "Hz")
                    LabeledSlider(title: "Highest", value: $vm.settings.highFrequency, range: 440...1760, unit: "Hz")
                }
                Section("Playback") {
                    LabeledSlider(title: "Note length", value: $vm.settings.noteDuration, range: 0.05...0.6, unit: "s", fractionDigits: 2)
                    Toggle("Pan left to right", isOn: $vm.settings.stereoPanning)
                    Toggle("Speak value while scrubbing", isOn: $vm.settings.speakOnScrub)
                }
                Section {
                    Text("Higher values play higher pitches on an exponential scale, so equal data steps sound like equal musical intervals.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Sound")
        }
    }
}

private struct LabeledSlider: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let unit: String
    var fractionDigits = 0

    var body: some View {
        VStack(alignment: .leading) {
            HStack { Text(title); Spacer(); Text(String(format: "%.\(fractionDigits)f %@", value, unit)).monospacedDigit().foregroundStyle(.secondary) }
            Slider(value: $value, in: range)
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue(String(format: "%.\(fractionDigits)f %@", value, unit))
    }
}
