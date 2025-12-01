//
//  AudioPattern.swift
//  Water Eject
//
//  Defines audio-only presets used for water ejection tones.
//

import Foundation

enum VibrationPattern: String, CaseIterable, Identifiable, Equatable {
    case continuous = "Continuous"
    case pulsing = "Pulsing"
    case wave = "Wave"
    case rapid = "Rapid"
    case strong = "Strong"

    var id: String { rawValue }

    var description: String {
        switch self {
        case .continuous:
            return "150-300Hz sweep - complete coverage"
        case .pulsing:
            return "165Hz pulses - 94% effective! 🎯"
        case .wave:
            return "Smooth frequency wave - thorough clean"
        case .rapid:
            return "Multi-frequency blast - stubborn water"
        case .strong:
            return "165Hz focus - maximum power 💥"
        }
    }

    var icon: String {
        switch self {
        case .continuous:
            return "waveform.path"
        case .pulsing:
            return "dot.radiowaves.left.and.right"
        case .wave:
            return "waveform.path.ecg"
        case .rapid:
            return "bolt.fill"
        case .strong:
            return "flame.fill"
        }
    }
}
