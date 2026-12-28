import AVFoundation

/// Renders a continuous sine tone whose pitch and pan follow data values (an "audio graph").
final class SonificationEngine: @unchecked Sendable {
    private let engine = AVAudioEngine()
    private var source: AVAudioSourceNode?
    private let lock = NSLock()
    private var frequency: Double = 440
    private var amplitude: Double = 0
    private var phase: Double = 0
    private var sampleRate: Double = 44_100
    private var configured = false

    private func configureIfNeeded() throws {
        guard !configured else { return }
        try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try AVAudioSession.sharedInstance().setActive(true)
        let format = engine.outputNode.inputFormat(forBus: 0)
        sampleRate = format.sampleRate > 0 ? format.sampleRate : 44_100
        let mono = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        let node = AVAudioSourceNode(format: mono) { [weak self] _, _, frameCount, audioBufferList in
            guard let self else { return noErr }
            self.lock.lock()
            let f = self.frequency, a = self.amplitude
            var p = self.phase
            self.lock.unlock()
            let step = 2 * Double.pi * f / self.sampleRate
            let buffers = UnsafeMutableAudioBufferListPointer(audioBufferList)
            for frame in 0..<Int(frameCount) {
                let s = Float(sin(p) * a)
                p += step
                if p > 2 * .pi { p -= 2 * .pi }
                for buf in buffers { buf.mData?.assumingMemoryBound(to: Float.self)[frame] = s }
            }
            self.lock.lock(); self.phase = p; self.lock.unlock()
            return noErr
        }
        engine.attach(node)
        engine.connect(node, to: engine.mainMixerNode, format: mono)
        source = node
        configured = true
    }

    func start() throws {
        try configureIfNeeded()
        if !engine.isRunning { try engine.start() }
    }

    func setTone(frequency: Double, amplitude: Double, pan: Float) {
        lock.lock(); self.frequency = frequency; self.amplitude = amplitude; lock.unlock()
        source?.pan = pan
    }

    func silence() {
        lock.lock(); amplitude = 0; lock.unlock()
    }

    func stop() {
        silence()
        engine.pause()
    }

    /// Exponential (musical) mapping of a 0...1 value onto a frequency range.
    static func frequency(for normalised: Double, settings: SonificationSettings) -> Double {
        let n = min(max(normalised, 0), 1)
        return settings.lowFrequency * pow(settings.highFrequency / settings.lowFrequency, n)
    }
}
