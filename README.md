# SoundSight — Accessibility Audio Graphs

SoundSight makes charts usable without sight. It exposes data to the system **Audio Graphs** feature (`AXChartDescriptor`), turns series into pitch and stereo pan with an `AVAudioEngine` sonifier, and mirrors live system accessibility settings.

## Features
- **Audio Graph descriptor** — `AXChartDescriptorRepresentable` + `.accessibilityChartDescriptor` give VoiceOver users the rotor "Audio Graph" with summary, axes and points.
- **Custom sonification** — `AVAudioSourceNode` sine tone; exponential value→pitch mapping, value→stereo pan, play-as-sound for a whole series.
- **Non-visual exploration** — `accessibilityAdjustableAction` steps through points, jump to peak/low, spoken announcements, selection haptics.
- **Adaptive UI** — live status of VoiceOver, Switch Control, Reduce Motion, Bold Text, Increase Contrast, Differentiate Without Color and more via `UIAccessibility` notifications; chart adapts (thicker strokes, shape markers).

## Architecture (MVVM)
- Models: `DataSeries`, `DataPoint`, `SonificationSettings`
- Services: `SeriesRepository`, `SonificationEngine`, `AccessibilityStatusMonitor`
- ViewModels: `ExploreViewModel`, `AccessibilityViewModel` (`@MainActor`)
- Views: SwiftUI + Swift Charts, no business logic

## Build
```
xcodegen generate
open SoundSight.xcodeproj
```
iOS 16.2+. Try it with VoiceOver on a device: focus the chart, use the rotor → Audio Graph.

## Apple documentation
- [Audio Graphs / AXChartDescriptor](https://developer.apple.com/documentation/accessibility/axchartdescriptor)
- [accessibilityChartDescriptor(_:)](https://developer.apple.com/documentation/swiftui/view/accessibilitychartdescriptor(_:))
- [UIAccessibility](https://developer.apple.com/documentation/uikit/uiaccessibility)
- [AVAudioSourceNode](https://developer.apple.com/documentation/avfaudio/avaudiosourcenode)
