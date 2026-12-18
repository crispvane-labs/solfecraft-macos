#if !SOLFECRAFT_MAC_XCODE_APP
import SolfecraftMacCore
#endif
import SwiftUI

struct LessonMacView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Bindable var store: SolfecraftMacStore

    @State private var lastPressedKeyId: String?

    private var lesson: GuidedScaleLesson {
        store.activeLesson
    }

    private var currentStep: GuidedLessonStep? {
        guard store.lessonStepIndex < lesson.steps.count else { return nil }
        return lesson.steps[store.lessonStepIndex]
    }

    private var isCompleted: Bool {
        store.lessonStepIndex >= lesson.steps.count
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Label("Guided Scale Lesson", systemImage: "music.note.list")
                            .font(.title3.bold())
                        Spacer()
                        Text("\(store.xpTotal) XP")
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(Color.secondary.opacity(0.18)))
                    }

                    HStack(spacing: 8) {
                        ForEach(GuidedScaleLesson.allLessons) { candidate in
                            Button(candidate.title) {
                                store.selectLesson(candidate.id)
                            }
                            .buttonStyle(SolfecraftButtonStyle(compact: true))
                            .opacity(store.activeLessonId == candidate.id ? 1.0 : 0.55)
                        }
                    }

                    Text(lesson.subtitle)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .solfecraftCard(colorScheme: colorScheme)

                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text(isCompleted ? "Lesson Complete!" : "Step \(store.lessonStepIndex + 1) of \(lesson.steps.count)")
                            .font(.headline)
                        Spacer()
                        Button(store.soundEnabled ? "Sound On" : "Muted") {
                            store.soundEnabled.toggle()
                        }
                        .buttonStyle(SolfecraftButtonStyle(compact: true))
                    }

                    ProgressView(
                        value: Double(min(store.lessonStepIndex, lesson.steps.count)),
                        total: Double(lesson.steps.count)
                    )

                    if let step = currentStep {
                        Text("\(step.degreeLabel): \(step.hint)")
                            .font(.title3.weight(.semibold))
                    } else {
                        Text("You completed \(lesson.title)! Click Reset Lesson to practice again or switch scales above.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    if let feedback = store.lessonFeedbackMessage {
                        Text(feedback)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(store.lessonFeedbackIsError ? .orange : .green)
                    }

                    HStack(spacing: 10) {
                        Button("Hear Scale") {
                            store.auditionActiveScale()
                        }
                        .buttonStyle(SolfecraftButtonStyle(compact: true))

                        Button("Reset Lesson") {
                            store.resetActiveLesson()
                        }
                        .buttonStyle(SolfecraftButtonStyle(compact: true))
                    }
                }
                .solfecraftCard(colorScheme: colorScheme)

                VStack(alignment: .leading, spacing: 10) {
                    Text("Interactive Piano (C4 – C5)")
                        .font(.headline)
                    Text("Click any key to audition its synthesized piano tone and answer the active step.")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    MacPianoKeybed(
                        lastPressedKeyId: lastPressedKeyId,
                        onPressKey: { key in
                            lastPressedKeyId = key.id
                            store.pressPianoKey(key)
                        }
                    )
                }
                .solfecraftCard(colorScheme: colorScheme)
            }
            .padding(20)
        }
    }
}

private struct MacPianoKeybed: View {
    let lastPressedKeyId: String?
    let onPressKey: (PianoKeySpec) -> Void

    private var whiteKeys: [PianoKeySpec] {
        PianoKeySpec.oneOctaveC4ToC5.filter { !$0.isSharp }
    }

    private var blackKeys: [PianoKeySpec] {
        PianoKeySpec.oneOctaveC4ToC5.filter { $0.isSharp }
    }

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                ForEach(blackKeys) { key in
                    Button(key.label) {
                        onPressKey(key)
                    }
                    .buttonStyle(SolfecraftButtonStyle(compact: true))
                    .frame(maxWidth: .infinity)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(lastPressedKeyId == key.id ? Color.accentColor : Color.clear, lineWidth: 2)
                    )
                    .accessibilityLabel("Sharp key \(key.id)")
                }
            }

            HStack(spacing: 6) {
                ForEach(whiteKeys) { key in
                    Button {
                        onPressKey(key)
                    } label: {
                        VStack {
                            Spacer()
                            Text(key.label)
                                .font(.caption.weight(.bold))
                        }
                        .frame(maxWidth: .infinity, minHeight: 96)
                    }
                    .buttonStyle(SolfecraftButtonStyle(compact: true))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(lastPressedKeyId == key.id ? Color.accentColor : Color.clear, lineWidth: 2)
                    )
                    .accessibilityLabel("Natural key \(key.id)")
                }
            }
        }
    }
}
