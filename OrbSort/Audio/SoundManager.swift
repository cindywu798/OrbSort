import AVFoundation
import Foundation

/// Lock-free DSP generator for a soft Rain-on-Atelier-Glass ambient bed.
private final class AtelierRainDSP {
    var enabled: Bool = false
    var targetGain: Float = 0.0
    var currentGain: Float = 0.0

    private var rngState: UInt64 = 0x6C62_272E_07BB_0142
    private var b0: Float = 0
    private var b1: Float = 0
    private var b2: Float = 0
    private var b3: Float = 0
    private var b4: Float = 0
    private var b5: Float = 0
    private var b6: Float = 0
    private var lpState: Float = 0
    private var lfoPhase: Double = 0
    private let sampleRate: Double = 44_100.0

    private func nextWhite() -> Float {
        var x = rngState
        x ^= x >> 12
        x ^= x << 25
        x ^= x >> 27
        rngState = x
        let mixed = x &* 2_685_821_657_736_338_717
        let normalized = Double(mixed >> 11) / Double(1 << 53)
        return Float(normalized * 2.0 - 1.0)
    }

    func nextSample() -> Float {
        let step: Float = 0.00035
        if currentGain < targetGain {
            currentGain = min(targetGain, currentGain + step)
        } else if currentGain > targetGain {
            currentGain = max(targetGain, currentGain - step)
        }
        guard enabled || currentGain > 0.0001 else { return 0 }

        let white = nextWhite()
        b0 = 0.99886 * b0 + white * 0.0555179
        b1 = 0.99332 * b1 + white * 0.0750759
        b2 = 0.96900 * b2 + white * 0.1538520
        b3 = 0.86650 * b3 + white * 0.3104856
        b4 = 0.55000 * b4 + white * 0.5329522
        b5 = -0.7616 * b5 - white * 0.0168980
        let pink = (b0 + b1 + b2 + b3 + b4 + b5 + b6 + white * 0.5362) * 0.022
        b6 = white * 0.115926

        lfoPhase += (2.0 * Double.pi * 0.07) / sampleRate
        if lfoPhase > 2.0 * Double.pi { lfoPhase -= 2.0 * Double.pi }
        let swell = Float(0.68 + 0.32 * sin(lfoPhase))

        lpState = lpState + 0.055 * (pink - lpState)
        return lpState * swell * currentGain
    }
}

/// Procedural Murano glass & crystal marimba audio synthesizer (zero external audio files, polite .ambient session).
final class SoundManager {
    static let shared = SoundManager()

    var isSoundEnabled: Bool {
        get {
            if UserDefaults.standard.object(forKey: "OrbSort.soundEnabled") == nil { return true }
            return UserDefaults.standard.bool(forKey: "OrbSort.soundEnabled")
        }
        set {
            UserDefaults.standard.set(newValue, forKey: "OrbSort.soundEnabled")
            syncAmbientState()
        }
    }

    var isAmbientEnabled: Bool {
        get {
            if UserDefaults.standard.object(forKey: "OrbSort.ambientEnabled") == nil { return false }
            return UserDefaults.standard.bool(forKey: "OrbSort.ambientEnabled")
        }
        set {
            UserDefaults.standard.set(newValue, forKey: "OrbSort.ambientEnabled")
            syncAmbientState()
        }
    }

    private let engine = AVAudioEngine()
    private let playerNodes: [AVAudioPlayerNode]
    private var nextNodeIndex = 0
    private let audioFormat: AVAudioFormat
    private let rainDSP = AtelierRainDSP()
    private var ambientNode: AVAudioSourceNode?
    private var isConfigured = false

    // Luminous C-major pentatonic crystal scale (C5, D5, E5, G5, A5, C6, D6, E6)
    private let crystalScale: [Double] = [523.25, 587.33, 659.25, 783.99, 880.00, 1046.50, 1174.66, 1318.51]

    private init() {
        self.audioFormat = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 1)!
        self.playerNodes = (0..<8).map { _ in AVAudioPlayerNode() }
        configureEngineIfNeeded()
        observeAudioSession()
        syncAmbientState()
    }

    private func observeAudioSession() {
        #if os(iOS)
        NotificationCenter.default.addObserver(
            forName: AVAudioSession.silenceSecondaryAudioHintNotification,
            object: AVAudioSession.sharedInstance(),
            queue: .main
        ) { [weak self] _ in
            self?.syncAmbientState()
        }
        NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification,
            object: AVAudioSession.sharedInstance(),
            queue: .main
        ) { [weak self] _ in
            self?.syncAmbientState()
        }
        #endif
    }

    private var shouldSilenceAmbientForOtherAudio: Bool {
        #if os(iOS)
        return AVAudioSession.sharedInstance().secondaryAudioShouldBeSilencedHint
        #else
        return false
        #endif
    }

    private func configureEngineIfNeeded() {
        guard !isConfigured else { return }
        #if os(iOS)
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)
        #endif

        for node in playerNodes {
            engine.attach(node)
            engine.connect(node, to: engine.mainMixerNode, format: audioFormat)
        }

        let capturedDSP = rainDSP
        let source = AVAudioSourceNode(format: audioFormat) { _, _, frameCount, audioBufferList -> OSStatus in
            let ablPointer = UnsafeMutableAudioBufferListPointer(audioBufferList)
            let frames = Int(frameCount)
            for frame in 0..<frames {
                let sample = capturedDSP.nextSample()
                for buffer in ablPointer {
                    if let data = buffer.mData {
                        data.assumingMemoryBound(to: Float.self)[frame] = sample
                    }
                }
            }
            return noErr
        }
        ambientNode = source
        engine.attach(source)
        engine.connect(source, to: engine.mainMixerNode, format: audioFormat)

        engine.prepare()
        do {
            try engine.start()
            isConfigured = true
        } catch {
            isConfigured = false
        }
    }

    private func ensureRunning() -> Bool {
        guard isSoundEnabled else { return false }
        if !isConfigured { configureEngineIfNeeded() }
        if !engine.isRunning {
            try? engine.start()
        }
        return engine.isRunning
    }

    func syncAmbientState() {
        let shouldPlay = isSoundEnabled && isAmbientEnabled && !shouldSilenceAmbientForOtherAudio
        if shouldPlay {
            guard ensureRunning() else { return }
            rainDSP.enabled = true
            rainDSP.targetGain = 0.65
        } else {
            rainDSP.enabled = false
            rainDSP.targetGain = 0.0
        }
    }

    func setSceneActive(_ active: Bool) {
        if active {
            syncAmbientState()
        } else {
            rainDSP.enabled = false
            rainDSP.targetGain = 0.0
        }
    }

    // MARK: - Core Synthesizer

    private func scheduleSynth(duration: Double, generator: (Double, Double) -> Float) {
        guard ensureRunning() else { return }
        let sr = audioFormat.sampleRate
        let frames = AVAudioFrameCount(max(1, Int(sr * duration)))
        guard let buffer = AVAudioPCMBuffer(pcmFormat: audioFormat, frameCapacity: frames),
              let ptr = buffer.floatChannelData?[0] else { return }
        buffer.frameLength = frames

        for i in 0..<Int(frames) {
            let t = Double(i) / Double(frames)
            let timeSec = Double(i) / sr
            ptr[i] = generator(t, timeSec)
        }

        let node = playerNodes[nextNodeIndex]
        nextNodeIndex = (nextNodeIndex + 1) % playerNodes.count
        node.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
        if !node.isPlaying {
            node.play()
        }
    }

    // MARK: - Tactile Murano Glass & Marimba SFX

    /// Delicate upward crystal lift clink when selecting a tube.
    func playOrbLift() {
        let sr = audioFormat.sampleRate
        var p1 = 0.0
        var p2 = 0.0
        scheduleSynth(duration: 0.09) { t, _ in
            let f1 = 680.0 + 240.0 * t
            p1 += (2.0 * Double.pi * f1) / sr
            p2 += (2.0 * Double.pi * f1 * 2.52) / sr
            let env = min(1.0, t * 70.0) * pow(1.0 - t, 2.2)
            let sig = sin(p1) * 0.74 + sin(p2) * 0.26 * (1.0 - t)
            return Float(sig * env) * 0.14
        }
    }

    /// Soft glass settle when lowering a selected orb back into its source tube.
    func playOrbReturn() {
        let sr = audioFormat.sampleRate
        var p = 0.0
        scheduleSynth(duration: 0.075) { t, _ in
            let freq = 540.0 - 190.0 * t
            p += (2.0 * Double.pi * freq) / sr
            let env = min(1.0, t * 65.0) * pow(1.0 - t, 2.5)
            return Float(sin(p) * env) * 0.12
        }
    }

    /// Ascending glass marble plop as orbs settle into the destination tube.
    func playOrbDrop(stackSlot: Int, cascadeIndex: Int) {
        let scaleIdx = min(crystalScale.count - 1, max(0, stackSlot + cascadeIndex))
        let baseFreq = crystalScale[scaleIdx]
        let sr = audioFormat.sampleRate
        var p1 = 0.0
        var p2 = 0.0
        scheduleSynth(duration: 0.16) { t, _ in
            let glide = baseFreq * (1.0 - 0.06 * pow(1.0 - t, 3.0))
            p1 += (2.0 * Double.pi * glide) / sr
            p2 += (2.0 * Double.pi * glide * 2.0) / sr
            let env = min(1.0, t * 90.0) * pow(1.0 - t, 2.6)
            let tone = sin(p1) * 0.80 + sin(p2) * 0.20 * (1.0 - t)
            return Float(tone * env) * 0.17
        }
    }

    /// Radiant 3-note crystal chime chord when a vial is completely sorted and sealed!
    func playTubeComplete(completedCount: Int) {
        let rootIdx = min(crystalScale.count - 3, max(0, completedCount % 4))
        let notes = [crystalScale[rootIdx], crystalScale[rootIdx + 2], crystalScale[rootIdx + 3] * 1.25]
        for (idx, freq) in notes.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(idx) * 0.055) { [weak self] in
                guard let self else { return }
                let sr = self.audioFormat.sampleRate
                var p1 = 0.0
                var p2 = 0.0
                self.scheduleSynth(duration: 0.36) { t, _ in
                    p1 += (2.0 * Double.pi * freq) / sr
                    p2 += (2.0 * Double.pi * freq * 2.003) / sr
                    let env = min(1.0, t * 80.0) * pow(1.0 - t, 2.0)
                    return Float((sin(p1) * 0.78 + sin(p2) * 0.22 * (1.0 - t)) * env) * 0.14
                }
            }
        }
    }

    /// Frosted silver shimmer when a Mystery Orb unveils its color.
    func playMysteryReveal() {
        let sr = audioFormat.sampleRate
        var p1 = 0.0
        var p2 = 0.0
        scheduleSynth(duration: 0.22) { t, _ in
            let f = 1174.66 + 392.0 * t
            p1 += (2.0 * Double.pi * f) / sr
            p2 += (2.0 * Double.pi * f * 1.5) / sr
            let env = min(1.0, t * 65.0) * pow(1.0 - t, 2.1)
            return Float((sin(p1) * 0.65 + sin(p2) * 0.35) * env) * 0.12
        }
    }

    /// Muted low glass knock for an illegal move tap.
    func playInvalidTap() {
        let sr = audioFormat.sampleRate
        var p = 0.0
        scheduleSynth(duration: 0.085) { t, _ in
            let freq = 210.0 - 70.0 * t
            p += (2.0 * Double.pi * freq) / sr
            let env = min(1.0, t * 55.0) * pow(1.0 - t, 2.8)
            return Float(sin(p) * env) * 0.16
        }
    }

    /// Crisp subtle tick for Undo / Restart / UI buttons.
    func playUndo() {
        let sr = audioFormat.sampleRate
        var p = 0.0
        scheduleSynth(duration: 0.08) { t, _ in
            let freq = 580.0 - 220.0 * t
            p += (2.0 * Double.pi * freq) / sr
            let env = min(1.0, t * 70.0) * pow(1.0 - t, 2.4)
            return Float(sin(p) * env) * 0.12
        }
    }

    /// Warm golden chime for Hint or adding a bonus glass vessel.
    func playHintChime() {
        let freqs: [Double] = [783.99, 1046.50]
        for (idx, freq) in freqs.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(idx) * 0.07) { [weak self] in
                guard let self else { return }
                let sr = self.audioFormat.sampleRate
                var p = 0.0
                self.scheduleSynth(duration: 0.25) { t, _ in
                    p += (2.0 * Double.pi * freq) / sr
                    let env = min(1.0, t * 60.0) * pow(1.0 - t, 2.1)
                    return Float(sin(p) * env) * 0.13
                }
            }
        }
    }

    /// Celebratory ascending Murano glass harp arpeggio on Level Clear!
    func playLevelVictory() {
        let notes: [Double] = [523.25, 659.25, 783.99, 1046.50, 1318.51]
        for (idx, freq) in notes.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(idx) * 0.085) { [weak self] in
                guard let self else { return }
                let sr = self.audioFormat.sampleRate
                var p1 = 0.0
                var p2 = 0.0
                self.scheduleSynth(duration: idx == notes.count - 1 ? 0.85 : 0.42) { t, _ in
                    p1 += (2.0 * Double.pi * freq) / sr
                    p2 += (2.0 * Double.pi * freq * 2.0) / sr
                    let env = min(1.0, t * 55.0) * pow(1.0 - t, 1.7)
                    return Float((sin(p1) * 0.80 + sin(p2) * 0.20) * env) * 0.16
                }
            }
        }
    }
}
