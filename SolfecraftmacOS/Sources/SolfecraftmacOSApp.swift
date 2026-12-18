import AppKit
#if !SOLFECRAFT_MAC_XCODE_APP
import SolfecraftMacCore
#endif
import SwiftUI

final class SolfecraftAppDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !flag {
            for window in sender.windows {
                window.makeKeyAndOrderFront(self)
            }
        }
        return true
    }
}

@main
struct SolfecraftmacOSApp: App {
    @NSApplicationDelegateAdaptor(SolfecraftAppDelegate.self) private var appDelegate
    @State private var store = SolfecraftMacStore()

    var body: some Scene {
        WindowGroup("Solfecraft") {
            SolfecraftMacRootView(store: store)
                .frame(minWidth: 820, minHeight: 560)
        }
        .commands {
            // macOS About placement rule: strictly under the Solfecraft application menu (NOT Help).
            CommandGroup(replacing: .appInfo) {
                Button("About Solfecraft") {
                    store.showAboutSheet = true
                }
            }

            // Single-instance Settings menu with Switch Light/Dark modes nested under Settings.
            CommandMenu("Settings") {
                Button("Switch Light/Dark modes") {
                    store.toggleAppearanceMode()
                }
                Button("Shortcut Keys...") {
                    store.selectedSection = .tools
                }
            }

            // Standardized Help menu sorted alphabetically below macOS native Search Help (NO About item).
            CommandGroup(replacing: .help) {
                ForEach(HelpMenuTopic.alphabetical) { topic in
                    Button(topic.title) {
                        store.openHelpTopic(topic)
                    }
                }
            }
        }

        Settings {
            ToolsSettingsMacView(store: store)
                .frame(minWidth: 560, minHeight: 480)
                .preferredColorScheme(store.preferredColorScheme)
        }
    }
}
