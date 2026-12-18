import AppKit
import Foundation
import Observation
#if !SOLFECRAFT_MAC_XCODE_APP
import SolfecraftMacCore
#endif
import SwiftUI

@MainActor
@Observable
final class SolfecraftMacStore {
    private enum StorageKey {
        static let shortcutBindings = "solfecraft.mac.shortcut_key_bindings_v1"
        static let appearanceMode = "solfecraft.mac.appearance_mode_v1"
        static let soundEnabled = "solfecraft.mac.sound_enabled_v1"
        static let xpTotal = "solfecraft.mac.xp_total_v1"
        static let activeLessonId = "solfecraft.mac.active_lesson_id_v1"
    }

    private let defaults: UserDefaults
    private let audioEngine = SolfecraftMacAudioEngine()

    var selectedSection: SolfecraftSection = .path
    var appearanceMode: AppAppearanceMode {
        didSet {
            defaults.set(appearanceMode.rawValue, forKey: StorageKey.appearanceMode)
            applyWindowAppearance()
        }
    }
    var soundEnabled: Bool {
        didSet { defaults.set(soundEnabled, forKey: StorageKey.soundEnabled) }
    }
    var shortcutBindings: [String: String] {
        didSet {
            let encoded = ShortcutKeysEngine.encode(shortcutBindings)
            if encoded.isEmpty {
                defaults.removeObject(forKey: StorageKey.shortcutBindings)
            } else {
                defaults.set(encoded, forKey: StorageKey.shortcutBindings)
            }
        }
    }

    var searchQuery: String = ""
    var xpTotal: Int {
        didSet { defaults.set(xpTotal, forKey: StorageKey.xpTotal) }
    }
    var activeLessonId: String {
        didSet { defaults.set(activeLessonId, forKey: StorageKey.activeLessonId) }
    }
    var lessonStepIndex: Int = 0
    var lessonFeedbackMessage: String?
    var lessonFeedbackIsError: Bool = false
    var showShortcutGuideSheet: Bool = false
    var activeHelpTopic: HelpMenuTopic?
    var showAboutSheet: Bool = false
    var lastStatusMessage: String?

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let rawMode = defaults.string(forKey: StorageKey.appearanceMode)
        self.appearanceMode = rawMode.flatMap(AppAppearanceMode.init(rawValue:)) ?? .system
        if defaults.object(forKey: StorageKey.soundEnabled) == nil {
            self.soundEnabled = true
        } else {
            self.soundEnabled = defaults.bool(forKey: StorageKey.soundEnabled)
        }
        // Vanilla install / first start-up: strictly zero shortcut keys assigned.
        self.shortcutBindings = ShortcutKeysEngine.decode(defaults.string(forKey: StorageKey.shortcutBindings))
        self.xpTotal = defaults.integer(forKey: StorageKey.xpTotal)
        self.activeLessonId = defaults.string(forKey: StorageKey.activeLessonId) ?? GuidedScaleLesson.cMajor.id
        applyWindowAppearance()
    }

    var activeLesson: GuidedScaleLesson {
        GuidedScaleLesson.byId(activeLessonId)
    }

    func selectLesson(_ lessonId: String) {
        activeLessonId = GuidedScaleLesson.byId(lessonId).id
        lessonStepIndex = 0
        lessonFeedbackMessage = nil
        lessonFeedbackIsError = false
    }

    func pressPianoKey(_ key: PianoKeySpec) {
        audioEngine.playFrequency(key.frequencyHz(), soundEnabled: soundEnabled)
        let outcome = GuidedLessonEvaluator.evaluate(
            lesson: activeLesson,
            currentStepIndex: lessonStepIndex,
            pressedKeyId: key.id
        )
        lessonStepIndex = outcome.nextStepIndex
        if outcome.isCorrect {
            xpTotal += outcome.xpEarned
            lessonFeedbackIsError = false
            lessonFeedbackMessage = outcome.completedLesson
                ? "Scale completed! +\(outcome.xpEarned) XP"
                : "Correct (\(key.label))! +\(outcome.xpEarned) XP"
        } else if lessonStepIndex < activeLesson.steps.count {
            let expected = activeLesson.steps[lessonStepIndex].targetKeyId
            lessonFeedbackIsError = true
            lessonFeedbackMessage = "Played \(key.label) — try \(expected)"
        }
    }

    func auditionActiveScale() {
        let freqs = activeLesson.steps.compactMap { PianoKeySpec.byId($0.targetKeyId)?.frequencyHz() }
        audioEngine.playSequence(freqs, soundEnabled: soundEnabled)
    }

    func resetActiveLesson() {
        audioEngine.stopAll()
        lessonStepIndex = 0
        lessonFeedbackMessage = nil
        lessonFeedbackIsError = false
    }

    var preferredColorScheme: ColorScheme? {
        switch appearanceMode {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    func applyWindowAppearance() {
        switch appearanceMode {
        case .system:
            NSApp?.appearance = nil
        case .light:
            NSApp?.appearance = NSAppearance(named: .aqua)
        case .dark:
            NSApp?.appearance = NSAppearance(named: .darkAqua)
        }
    }

    func toggleAppearanceMode() {
        appearanceMode = appearanceMode.nextMode
    }

    func setShortcutBinding(actionId: String, rawCombo: String?) {
        shortcutBindings = ShortcutKeysEngine.assignBinding(
            current: shortcutBindings,
            actionId: actionId,
            rawCombo: rawCombo
        )
    }

    func clearAllShortcutBindings() {
        shortcutBindings = ShortcutKeysEngine.defaultBindings
        lastStatusMessage = "All shortcut keys cleared (vanilla default restored)."
    }

    func openHelpTopic(_ topic: HelpMenuTopic) {
        switch topic {
        case .shortcutKeys:
            showShortcutGuideSheet = true
        case .insertSearchOperator:
            selectedSection = .search
            if searchQuery.isEmpty {
                searchQuery = "area:audio AND "
            } else if !searchQuery.hasSuffix(" ") {
                searchQuery += " AND "
            } else {
                searchQuery += "AND "
            }
            lastStatusMessage = "Inserted Boolean search operator into Master Search."
        default:
            activeHelpTopic = topic
        }
    }

    func perform(action: ShortcutAction) {
        switch action.id {
        case "help_shortcut_keys":
            showShortcutGuideSheet = true
        case "sound_mute_toggle":
            soundEnabled.toggle()
            if !soundEnabled { audioEngine.stopAll() }
            lastStatusMessage = soundEnabled ? "Audio enabled" : "Audio muted"
        case "stop_all_audio":
            audioEngine.stopAll()
            lastStatusMessage = "Stopped all active audio"
        default:
            selectedSection = action.targetSection
            lastStatusMessage = "Opened \(action.label)"
        }
    }
}
