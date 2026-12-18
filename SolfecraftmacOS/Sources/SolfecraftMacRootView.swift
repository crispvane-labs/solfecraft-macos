#if !SOLFECRAFT_MAC_XCODE_APP
import SolfecraftMacCore
#endif
import SwiftUI

struct SolfecraftMacRootView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Bindable var store: SolfecraftMacStore

    var body: some View {
        NavigationSplitView {
            List(SolfecraftSection.allCases, selection: Binding(
                get: { store.selectedSection },
                set: { if let next = $0 { store.selectedSection = next } }
            )) { section in
                Label(section.title, systemImage: section.systemImage)
                    .tag(section)
            }
            .navigationSplitViewColumnWidth(min: 180, ideal: 210)
        } detail: {
            Group {
                switch store.selectedSection {
                case .path:
                    PathMacView(store: store)
                case .lesson:
                    LessonMacView(store: store)
                case .harmony:
                    HarmonyMacView(store: store)
                case .tools:
                    ToolsSettingsMacView(store: store)
                case .search:
                    MasterSearchMacView(store: store)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .navigationTitle("Solfecraft — \(store.selectedSection.title)")
        }
        .preferredColorScheme(store.preferredColorScheme)
        .sheet(isPresented: $store.showShortcutGuideSheet) {
            HelpShortcutKeysSheet(
                bindings: store.shortcutBindings,
                onCustomizeInSettings: {
                    store.selectedSection = .tools
                }
            )
        }
        .sheet(item: $store.activeHelpTopic) { topic in
            HelpTopicInfoSheet(topic: topic)
        }
        .sheet(isPresented: $store.showAboutSheet) {
            AboutSolfecraftSheet()
        }
    }
}

private struct PathMacView: View {
    @Environment(\.colorScheme) private var colorScheme
    var store: SolfecraftMacStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Welcome to Solfecraft for macOS")
                        .font(.title2.bold())
                    Text("Feature 1 Foundation: App Sandbox–enabled macOS workspace, standardized macOS menu bar (Solfecraft → About Solfecraft, Settings → Switch Light/Dark modes, alphabetized Help menu), high-contrast rounded buttons, Help → Shortcut Keys (A–Z), and Settings → Shortcut Keys customizer with zero vanilla defaults.")
                        .font(.body)
                        .foregroundStyle(.secondary)
                    HStack(spacing: 10) {
                        Button("Open Shortcut Keys Guide") {
                            store.showShortcutGuideSheet = true
                        }
                        .buttonStyle(SolfecraftButtonStyle())

                        Button("Switch Light/Dark Modes (\(store.appearanceMode.title))") {
                            store.toggleAppearanceMode()
                        }
                        .buttonStyle(SolfecraftButtonStyle())

                        Button("Open Settings") {
                            store.selectedSection = .tools
                        }
                        .buttonStyle(SolfecraftButtonStyle())
                    }
                }
                .solfecraftCard(colorScheme: colorScheme)

                if let status = store.lastStatusMessage {
                    Text(status)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                }
            }
            .padding(20)
        }
    }
}

private struct LessonMacPlaceholderView: View {
    @Environment(\.colorScheme) private var colorScheme
    var store: SolfecraftMacStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Guided Lessons & Interactive Piano")
                    .font(.title2.bold())
                Text("Scheduled Feature 2: Offline AVAudioEngine Piano Synthesizer, C4–C5 Interactive Keybed, and Guided Scale Lessons.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                Button("Open Shortcut Keys (A–Z)") {
                    store.showShortcutGuideSheet = true
                }
                .buttonStyle(SolfecraftButtonStyle())
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .solfecraftCard(colorScheme: colorScheme)
            .padding(20)
        }
    }
}

private struct HarmonyMacPlaceholderView: View {
    @Environment(\.colorScheme) private var colorScheme
    var store: SolfecraftMacStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Harmony & Ear Training")
                    .font(.title2.bold())
                Text("Scheduled Feature 3: Interval & Triad Ear-Training drills with harmonic chord synthesis and accuracy tracking.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                Button("Customize Shortcut Keys") {
                    store.selectedSection = .tools
                }
                .buttonStyle(SolfecraftButtonStyle())
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .solfecraftCard(colorScheme: colorScheme)
            .padding(20)
        }
    }
}

struct ToolsSettingsMacView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Bindable var store: SolfecraftMacStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                ToolsMetronomeAndTunerMacCard(store: store)

                VStack(alignment: .leading, spacing: 10) {
                    Label("Switch Light/Dark modes", systemImage: "circle.lefthalf.filled")
                        .font(.headline)
                    Text("Switch Light/Dark modes to verify four-rounded-corner high-contrast monochrome buttons.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    HStack(spacing: 8) {
                        ForEach(AppAppearanceMode.allCases) { mode in
                            Button(mode.title) {
                                store.appearanceMode = mode
                            }
                            .buttonStyle(SolfecraftButtonStyle(compact: true))
                            .opacity(store.appearanceMode == mode ? 1.0 : 0.55)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .solfecraftCard(colorScheme: colorScheme)

                SettingsShortcutKeysSection(
                    bindings: store.shortcutBindings,
                    onSetBinding: store.setShortcutBinding,
                    onClearAll: store.clearAllShortcutBindings
                )
            }
            .padding(20)
        }
    }
}

private struct MasterSearchMacView: View {
    @Bindable var store: SolfecraftMacStore

    private var results: [ShortcutAction] {
        ShortcutAction.alphabetical.filter { action in
            BooleanSearchEngine.matches(
                query: store.searchQuery,
                action: action,
                assignedCombo: store.shortcutBindings[action.id]
            )
        }
    }

    var body: some View {
        VStack(spacing: 12) {
            TextField("Boolean search (AND, OR, NOT, -term, \"phrase\", area:audio)", text: $store.searchQuery)
                .textFieldStyle(.roundedBorder)
                .padding([.horizontal, .top], 20)

            List(results) { action in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(action.label)
                            .font(.subheadline.weight(.semibold))
                        Text("\(action.area.label) • \(action.detail)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button("Open") {
                        store.perform(action: action)
                    }
                    .buttonStyle(SolfecraftButtonStyle(compact: true))
                }
            }
        }
    }
}

private struct HelpTopicInfoSheet: View {
    @Environment(\.dismiss) private var dismiss
    let topic: HelpMenuTopic

    private var bodyCopy: String {
        switch topic {
        case .featuresAndUsage:
            return "Solfecraft for macOS is an offline, zero-PII music theory learning studio. Use the left sidebar to switch between Path, Lesson, Harmony, Tools & Settings, and Boolean Master Search."
        case .searchOperatorReference:
            return "Master Search supports Boolean operators:\n• AND (default between terms)\n• OR (either term matches)\n• NOT or -term (exclude matches)\n• \"exact phrase\" (quoted phrase)\n• area:audio, area:lesson, area:navigation, area:settings, area:tools, area:help"
        case .privacyAndSecurity:
            return "Solfecraft for macOS is 100% offline, App Sandbox–enabled, and zero-PII. No accounts, no tracking, and no network access are used.\n\nPrivacy Policy: https://crispvanelabs.com/solfecraft/privacy\nSupport: https://crispvanelabs.com/solfecraft/support"
        case .legalAndLicenses:
            return "Copyright © 2026 CrispVane Labs. All rights reserved.\nBuilt with Apple SwiftUI & Swift Standard Library.\n\nDocumentation: https://crispvanelabs.com/solfecraft/support"
        case .reportAConcern:
            return "Report bugs, accessibility issues, or security concerns at:\nhttps://crispvanelabs.com/solfecraft/support"
        case .thirdPartyNotices:
            return "Solfecraft for macOS bundles zero third-party tracking, analytics, or advertising SDKs. No external consent prompts are required."
        case .insertSearchOperator, .shortcutKeys:
            return ""
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(topic.title)
                .font(.title3.bold())
            Text(bodyCopy)
                .font(.body)
                .textSelection(.enabled)
            HStack {
                Spacer()
                Button("Close") {
                    dismiss()
                }
                .buttonStyle(SolfecraftButtonStyle())
            }
        }
        .padding(20)
        .frame(minWidth: 460)
    }
}

private struct AboutSolfecraftSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("About Solfecraft")
                .font(.title2.bold())
            Text("Solfecraft: Music Theory for macOS (v1.0.0)")
                .font(.subheadline.weight(.semibold))
            Text("100% offline, App Sandbox–enabled, zero-PII music theory learning studio by CrispVane Labs.\n\nSupport: https://crispvanelabs.com/solfecraft/support\nPrivacy Policy: https://crispvanelabs.com/solfecraft/privacy")
                .font(.body)
                .foregroundStyle(.secondary)
                .textSelection(.enabled)
            HStack {
                Spacer()
                Button("Close") {
                    dismiss()
                }
                .buttonStyle(SolfecraftButtonStyle())
            }
        }
        .padding(20)
        .frame(minWidth: 440)
    }
}
