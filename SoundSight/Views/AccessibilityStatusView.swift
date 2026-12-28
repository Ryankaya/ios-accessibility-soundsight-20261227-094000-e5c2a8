import SwiftUI

struct AccessibilityStatusView: View {
    @EnvironmentObject private var vm: AccessibilityViewModel

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("\(vm.activeCount) of \(vm.rows.count) system features active")
                        .font(.headline)
                } footer: {
                    Text("Updates live as you change Settings → Accessibility.")
                }
                Section("Adaptations") {
                    ForEach(vm.rows) { row in
                        HStack(spacing: 12) {
                            Image(systemName: row.symbol).frame(width: 28).foregroundStyle(row.isOn ? Color.accentColor : .secondary)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(row.title).font(.body)
                                Text(row.detail).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: row.isOn ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(row.isOn ? .green : .secondary)
                        }
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(row.title)
                        .accessibilityValue(row.isOn ? "On" : "Off")
                        .accessibilityHint(row.detail)
                    }
                }
            }
            .navigationTitle("Status")
        }
    }
}
