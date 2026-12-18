#if !SOLFECRAFT_MAC_XCODE_APP
import SolfecraftMacCore
#endif
import SwiftUI

struct ToolsMetronomeAndTunerMacCard: View {
    @Environment(\.colorScheme) private var colorScheme
    @Bindable var store: SolfecraftMacStore

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Label("Precision Metronome", systemImage: "metronome")
                        .font(.headline)
                    Spacer()
                    Text("\(store.metronomeBpm) BPM • \(store.metronomeTimeSignature.label)")
                        .font(.caption.monospaced().weight(.bold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(Color.secondary.opacity(0.18)))
                }

                HStack(spacing: 8) {
                    ForEach(0..<store.metronomeTimeSignature.beatsPerMeasure, id: \.self) { beatIdx in
                        let isActive = store.metronomeRunning && store.metronomeBeat == beatIdx
                        Circle()
                            .fill(
                                isActive
                                    ? (colorScheme == .dark ? Color.white : Color.black)
                                    : Color.secondary.opacity(0.28)
                            )
                            .frame(width: beatIdx == 0 ? 16 : 12, height: beatIdx == 0 ? 16 : 12)
                    }
                    Spacer()
                }

                Slider(
                    value: Binding(
                        get: { Double(store.metronomeBpm) },
                        set: { store.setMetronomeBpm(Int($0.rounded())) }
                    ),
                    in: Double(MetronomeEngineLogic.minBpm)...Double(MetronomeEngineLogic.maxBpm),
                    step: 1
                )

                HStack(spacing: 8) {
                    ForEach(MetronomeTimeSignature.allCases) { sig in
                        Button(sig.label) {
                            store.setMetronomeTimeSignature(sig)
                        }
                        .buttonStyle(SolfecraftButtonStyle(compact: true))
                        .opacity(store.metronomeTimeSignature == sig ? 1.0 : 0.55)
                    }
                }

                HStack(spacing: 10) {
                    Button(store.metronomeRunning ? "Stop Metronome" : "Start Metronome") {
                        store.toggleMetronome()
                    }
                    .buttonStyle(SolfecraftButtonStyle())

                    Button("Tap Tempo") {
                        store.registerTapTempo()
                    }
                    .buttonStyle(SolfecraftButtonStyle())
                }
            }
            .solfecraftCard(colorScheme: colorScheme)

            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Label("Concert A4 Reference", systemImage: "tuningfork")
                        .font(.headline)
                    Spacer()
                    Text("\(store.concertA4Hz) Hz")
                        .font(.caption.monospaced().weight(.bold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(Color.secondary.opacity(0.18)))
                }

                Text("Calibrate Concert A4 (415–444 Hz) and audition a pure reference pitch offline.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                HStack(spacing: 8) {
                    ForEach(ConcertTuningLogic.presetsHz, id: \.self) { hz in
                        Button("\(hz) Hz") {
                            store.setConcertA4Hz(hz)
                        }
                        .buttonStyle(SolfecraftButtonStyle(compact: true))
                        .opacity(store.concertA4Hz == hz ? 1.0 : 0.55)
                    }
                }

                Button("Play Concert A4 (\(store.concertA4Hz) Hz)") {
                    store.playConcertA4Reference()
                }
                .buttonStyle(SolfecraftButtonStyle())
            }
            .solfecraftCard(colorScheme: colorScheme)
        }
    }
}
