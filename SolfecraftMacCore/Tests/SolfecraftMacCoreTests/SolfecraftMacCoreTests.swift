import XCTest
@testable import SolfecraftMacCore

final class SolfecraftMacCoreTests: XCTestCase {

    func testVanillaDefaultHasZeroAssignedShortcutKeys() {
        XCTAssertTrue(ShortcutKeysEngine.defaultBindings.isEmpty)
        XCTAssertNil(ShortcutKeysEngine.matchAction(bindings: ShortcutKeysEngine.defaultBindings, combo: "Alt+1"))
        XCTAssertNil(ShortcutKeysEngine.matchAction(bindings: ShortcutKeysEngine.defaultBindings, combo: "Esc"))
    }

    func testShortcutActionsAreStrictlyAlphabeticalAndCoverAllAreas() {
        let alpha = ShortcutAction.alphabetical
        XCTAssertEqual(alpha.count, 24)
        let labels = alpha.map(\.label)
        let sorted = labels.sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
        XCTAssertEqual(labels, sorted)
        XCTAssertEqual(Set(alpha.map(\.area)), Set(ShortcutArea.allCases))
    }

    func testMacOSHelpMenuIsAlphabeticalAndExcludesAbout() {
        let topics = HelpMenuTopic.alphabetical
        let titles = topics.map(\.title)
        let sorted = titles.sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
        XCTAssertEqual(titles, sorted)
        XCTAssertFalse(titles.contains { $0.localizedCaseInsensitiveContains("about") })
        XCTAssertTrue(titles.contains("Shortcut Keys"))
    }

    func testNormalizeComboAssignConflictAndCodecRoundTrip() {
        XCTAssertEqual(ShortcutKeysEngine.normalizeCombo("shift + ctrl + m"), "Ctrl+Shift+M")
        XCTAssertNil(ShortcutKeysEngine.normalizeCombo("Ctrl+Alt"))
        XCTAssertNil(ShortcutKeysEngine.normalizeCombo("Ctrl+;DROP TABLE"))

        var bindings = ShortcutKeysEngine.defaultBindings
        bindings = ShortcutKeysEngine.assignBinding(current: bindings, actionId: "path_tab", rawCombo: "alt+1")
        XCTAssertEqual(ShortcutKeysEngine.findConflict(current: bindings, actionId: "lesson_tab", rawCombo: "ALT+1")?.id, "path_tab")

        bindings = ShortcutKeysEngine.assignBinding(current: bindings, actionId: "lesson_tab", rawCombo: "Alt+1")
        XCTAssertNil(bindings["path_tab"])
        XCTAssertEqual(bindings["lesson_tab"], "Alt+1")

        let encoded = ShortcutKeysEngine.encode(bindings)
        XCTAssertEqual(ShortcutKeysEngine.decode(encoded), bindings)

        bindings = ShortcutKeysEngine.assignBinding(current: bindings, actionId: "lesson_tab", rawCombo: nil)
        XCTAssertTrue(bindings.isEmpty)
    }

    func testBooleanSearchOperators() {
        let metronome = ShortcutAction.fromId("metronome_toggle")!
        let pathTab = ShortcutAction.fromId("path_tab")!

        XCTAssertTrue(BooleanSearchEngine.matches(query: "area:audio AND metronome", action: metronome, assignedCombo: "Ctrl+M"))
        XCTAssertFalse(BooleanSearchEngine.matches(query: "area:audio AND NOT metronome", action: metronome, assignedCombo: "Ctrl+M"))
        XCTAssertTrue(BooleanSearchEngine.matches(query: "metronome OR path", action: pathTab, assignedCombo: nil))
        XCTAssertFalse(BooleanSearchEngine.matches(query: "tab -path", action: pathTab, assignedCombo: nil))
    }

    func testPianoFrequenciesAndGuidedScaleEvaluation() {
        XCTAssertEqual(PianoKeySpec.byId("A4")!.frequencyHz(), 440.0, accuracy: 0.01)
        XCTAssertEqual(PianoKeySpec.byId("C4")!.frequencyHz(), 261.63, accuracy: 0.05)

        let lesson = GuidedScaleLesson.cMajor
        XCTAssertFalse(GuidedLessonEvaluator.evaluate(lesson: lesson, currentStepIndex: 0, pressedKeyId: "G4").isCorrect)

        var step = 0
        var xp = 0
        for item in lesson.steps {
            let out = GuidedLessonEvaluator.evaluate(lesson: lesson, currentStepIndex: step, pressedKeyId: item.targetKeyId)
            XCTAssertTrue(out.isCorrect)
            step = out.nextStepIndex
            xp += out.xpEarned
        }
        XCTAssertEqual(step, 8)
        XCTAssertEqual(xp, 95)
    }

    func testEarTrainingQuestionsAndAccuracy() {
        for seed in 0..<8 {
            let intervalQ = EarTrainingGenerator.makeQuestion(mode: .intervals, seed: seed)
            XCTAssertEqual(intervalQ.options.count, 4)
            XCTAssertEqual(Set(intervalQ.options.map(\.id)).count, 4)
            XCTAssertTrue(intervalQ.options.contains { $0.id == intervalQ.correctOptionId })

            let triadQ = EarTrainingGenerator.makeQuestion(mode: .triads, seed: seed)
            XCTAssertEqual(triadQ.options.count, 4)
            XCTAssertEqual(triadQ.midiNotes.count, 3)
        }
        XCTAssertEqual(EarTrainingGenerator.accuracyPercent(correct: 3, total: 4), 75)
    }

    func testMetronomeTapTempoAndConcertA4Bounds() {
        XCTAssertEqual(MetronomeEngineLogic.clampBpm(20), 40)
        XCTAssertEqual(MetronomeEngineLogic.clampBpm(300), 220)
        XCTAssertEqual(MetronomeEngineLogic.beatIntervalNanoseconds(bpm: 120), 500_000_000)
        XCTAssertEqual(MetronomeEngineLogic.computeTapTempoBpm(timestampsSec: [1.0, 1.5, 2.0, 2.5]), 120)
        XCTAssertNil(MetronomeEngineLogic.computeTapTempoBpm(timestampsSec: [1.0, 5.0]))
        XCTAssertEqual(ConcertTuningLogic.clampA4Hz(400), 415)
        XCTAssertEqual(ConcertTuningLogic.clampA4Hz(460), 444)
    }
}
