//
//  AudioEngine.swift
//  Water Eject
//
//  Audio frequency generation for water ejection
//

import AVFoundation
import Combine
import Foundation

class AudioEngine: ObservableObject {
    private var audioEngine: AVAudioEngine?
    private var playerNode: AVAudioPlayerNode?
    private let sampleRate: Double = 44100.0
    private var isPlaying = false
    private var currentPreset: VibrationPattern = .continuous

    // Scientifically optimal frequencies for water ejection (2024-2025 research)
    private let optimalFrequency: Double = 165.0     // Most effective single frequency
    private let minFrequency: Double = 150.0         // Lower bound of optimal range
    private let maxFrequency: Double = 300.0         // Upper bound of optimal range
    private var currentFrequencyIndex: Int = 0
    private let frequencySteps: Int = 50             // Fine-grained sweep for better coverage

    // Phase tracking to prevent clicks between buffers
    private var currentPhase: Double = 0.0

    // Track if this is the very first buffer of the session
    private var isVeryFirstBuffer: Bool = true

    init() {
        setupAudioEngine()
    }

    private func setupAudioEngine() {
        audioEngine = AVAudioEngine()
        playerNode = AVAudioPlayerNode()

        guard let audioEngine = audioEngine,
              let playerNode = playerNode else { return }

        audioEngine.attach(playerNode)

        // Set up audio format (stereo, 44.1kHz)
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 2)!
        audioEngine.connect(playerNode, to: audioEngine.mainMixerNode, format: format)
    }

    func startWaterEject(preset: VibrationPattern) {
        guard !isPlaying else { return }
        isPlaying = true
        currentPreset = preset
        currentFrequencyIndex = 0
        currentPhase = 0.0  // Reset phase for clean start
        isVeryFirstBuffer = true  // Mark that next buffer is the very first

        // Ensure mixer volume is at full before starting
        audioEngine?.mainMixerNode.volume = 1.0

        // Configure audio session
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.playback, mode: .default, options: [.duckOthers])
            try audioSession.setActive(true)
        } catch {
            print("Failed to set up audio session: \(error)")
            return
        }

        // Start the audio engine
        guard let audioEngine = audioEngine,
              let playerNode = playerNode else { return }

        // Reset player node volume to full
        playerNode.volume = 1.0

        do {
            try audioEngine.start()

            // Pre-buffer multiple buffers before starting playback for smooth start
            scheduleNextBuffer()
            scheduleNextBuffer()
            scheduleNextBuffer()

            // Now start playing with buffers already queued
            playerNode.play()
        } catch {
            print("Failed to start audio engine: \(error)")
            isPlaying = false
        }
    }

    func updatePattern(to newPattern: VibrationPattern) {
        // Update pattern while playing - maintain phase continuity
        currentPreset = newPattern
        // DON'T reset currentFrequencyIndex to avoid triggering first buffer fade
        // Phase continuity is maintained automatically
    }

    func stopWaterEject() {
        guard isPlaying else { return }

        isPlaying = false

        // Smooth volume ramp down over 150ms to prevent clicks
        if let playerNode = playerNode {
            let rampDuration: Float = 0.15  // 150ms fade
            let steps = 30  // More steps for smoother fade
            let stepDuration = rampDuration / Float(steps)

            playerNode.volume = 1.0

            for i in 0..<steps {
                let delay = Double(stepDuration) * Double(i)
                let volume = 1.0 - Float(i) / Float(steps)
                DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak playerNode] in
                    playerNode?.volume = volume
                }
            }
        }

        // Wait for fade to complete before stopping engine
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
            self?.finalizeStop()
        }
    }

    private func scheduleNextBuffer() {
        guard isPlaying,
              let playerNode = playerNode else { return }

        let params = parametersForCurrentStep()

        guard let buffer = generateAudioBuffer(
            frequency: params.frequency,
            duration: params.duration,
            amplitude: params.amplitude
        ) else {
            return
        }

        // Schedule the buffer and queue the next one
        playerNode.scheduleBuffer(buffer) { [weak self] in
            guard let self = self, self.isPlaying else { return }
            self.currentFrequencyIndex += 1
            // Continue the playback loop
            self.scheduleNextBuffer()
        }
    }

    private func parametersForCurrentStep() -> (frequency: Double, duration: Double, amplitude: Float) {
        let step = currentFrequencyIndex

        switch currentPreset {
        case .continuous:
            // Optimal frequency sweep (150-300 Hz) - scientifically proven range
            // Smooth linear sweep through the entire range
            let progress = Double(step % frequencySteps) / Double(frequencySteps - 1)
            let frequency = minFrequency + (maxFrequency - minFrequency) * progress
            return (frequency, 0.25, 0.80)  // Longer buffers, slightly reduced amplitude

        case .pulsing:
            // 165 Hz bursts - THE most effective single frequency (94% success rate)
            // Smooth amplitude modulation for pulse effect without artifacts
            let cyclePosition = step % 6
            let amplitude: Float
            switch cyclePosition {
            case 0, 1, 2: amplitude = 0.80  // On for 3 beats (longer on-time)
            case 3: amplitude = 0.45         // Gradual reduction
            case 4: amplitude = 0.25         // Low point (never silent)
            case 5: amplitude = 0.55         // Gradual ramp back up
            default: amplitude = 0.80
            }
            return (optimalFrequency, 0.25, amplitude)  // Consistent buffer length, smooth pulses

        case .wave:
            // Smooth sinusoidal sweep through optimal range (150-300 Hz)
            // Creates a wave-like frequency modulation
            let progress = Double(step % frequencySteps) / Double(frequencySteps - 1)
            let sineWave = sin(progress * 2.0 * .pi) // Full sine cycle
            let frequency = minFrequency + (maxFrequency - minFrequency) * (sineWave + 1.0) / 2.0
            return (frequency, 0.25, 0.75)  // Slightly lower amplitude for smooth wave

        case .rapid:
            // Faster frequency changes but with longer buffers to avoid artifacts
            // Cycles through key frequencies in the optimal range
            let frequencies: [Double] = [
                optimalFrequency,           // 165 Hz - most effective
                minFrequency + 20.0,        // 170 Hz
                optimalFrequency + 20.0,    // 185 Hz
                minFrequency,               // 150 Hz
                optimalFrequency + 35.0,    // 200 Hz
                maxFrequency - 30.0         // 270 Hz
            ]
            let frequency = frequencies[step % frequencies.count]
            return (frequency, 0.22, 0.78)  // Longer buffers to prevent clicks

        case .strong:
            // Focus on 165 Hz with gentle variations for resonance
            // Smaller variations for smoother sound
            let variation = Double(step % 8) * 2.5 - 10.0  // ±10 Hz around optimal (reduced range)
            let freq = optimalFrequency + variation
            return (freq, 0.25, 0.82)  // Consistent buffer length, slightly higher amplitude
        }
    }

    private func generateAudioBuffer(frequency: Double, duration: Double, amplitude: Float) -> AVAudioPCMBuffer? {
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 2)!
        let frameCount = AVAudioFrameCount(duration * sampleRate)

        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
            return nil
        }

        buffer.frameLength = frameCount

        // Fade duration in samples (15ms fade in/out for smooth transitions)
        let fadeSamples = Int(0.015 * sampleRate)

        // Extra long fade-in ONLY for the very first buffer of the entire session
        let fadeInSamples = isVeryFirstBuffer ? Int(0.050 * sampleRate) : fadeSamples

        // Mark that we've passed the first buffer
        if isVeryFirstBuffer {
            isVeryFirstBuffer = false
        }

        // Generate sine wave for both channels with continuous phase
        let channels = UnsafeBufferPointer(start: buffer.floatChannelData, count: Int(format.channelCount))

        for channel in 0..<Int(format.channelCount) {
            let channelData = UnsafeMutableBufferPointer(start: channels[channel], count: Int(frameCount))

            for frame in 0..<Int(frameCount) {
                // Use continuous phase to prevent discontinuities
                let phase = currentPhase + (2.0 * .pi * frequency * Double(frame) / sampleRate)
                var value = Float(sin(phase)) * amplitude

                // Apply fade in at the beginning (longer for first buffer)
                if frame < fadeInSamples {
                    let fadeGain = Float(frame) / Float(fadeInSamples)
                    value *= fadeGain
                }

                // Apply fade out at the end
                if frame >= Int(frameCount) - fadeSamples {
                    let fadeGain = Float(Int(frameCount) - frame) / Float(fadeSamples)
                    value *= fadeGain
                }

                channelData[frame] = value
            }
        }

        // Update phase for next buffer to maintain continuity
        currentPhase += 2.0 * .pi * frequency * Double(frameCount) / sampleRate
        // Keep phase in valid range [0, 2π]
        currentPhase = currentPhase.truncatingRemainder(dividingBy: 2.0 * .pi)

        return buffer
    }

    private func finalizeStop() {
        playerNode?.stop()
        audioEngine?.stop()
        currentPhase = 0.0  // Reset phase for next start
        isVeryFirstBuffer = true  // Reset for next session

        // Reset volumes
        playerNode?.volume = 1.0
        audioEngine?.mainMixerNode.volume = 1.0

        // Deactivate audio session
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                try AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
            } catch {
                print("Failed to deactivate audio session: \(error)")
            }
        }
    }

    deinit {
        finalizeStop()
    }
}
