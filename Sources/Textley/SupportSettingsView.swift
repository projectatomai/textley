import AppKit
import SwiftUI

/// Settings › Support: the standard Protomota rating and support rows plus the app version.
struct SupportSettingsView: View {
    let engagement: TextleyEngagement
    let showSupport: () -> Void

    var body: some View {
        Form {
            Section {
                HStack(spacing: 14) {
                    Image(nsImage: NSApp.applicationIconImage)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 48, height: 48)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Textley").font(.system(size: 17, weight: .semibold, design: .serif))
                        Text(versionText).foregroundStyle(.secondary).monospacedDigit()
                    }
                }
                .padding(.vertical, 4)
            }
            Section("Support Textley") {
                Button(action: showSupport) {
                    row("Share or send feedback", detail: "Ways to help Textley grow",
                        symbol: "heart", indicator: "chevron.right")
                }
                .accessibilityIdentifier("settingsSupportTextleyShare")
                Button {
                    engagement.recordReviewClick()
                    NSWorkspace.shared.open(TextleyEngagement.feedbackURL)
                } label: {
                    row("Share Your Experience", detail: "Tell us how Textley works for you", symbol: "star",
                        clicked: engagement.reviewClicked)
                }
                .accessibilityIdentifier("settingsRateTextley")
                Button {
                    engagement.recordClick(.support)
                    NSWorkspace.shared.open(TextleyEngagement.ticketsURL)
                } label: {
                    row("Technical Support", detail: "Personal help from a real person",
                        symbol: "headphones", clicked: engagement.hasClicked(.support))
                }
                .accessibilityIdentifier("settingsTechnicalSupport")
                Button {
                    engagement.recordClick(.apps)
                    NSWorkspace.shared.open(TextleyEngagement.protomotaAppsURL)
                } label: {
                    row("More Free Apps by Protomota", detail: "Explore more free apps from our studio",
                        symbol: "square.grid.2x2", clicked: engagement.hasClicked(.apps))
                }
                .accessibilityIdentifier("settingsProtomotaApps")
                Button(action: showSupport) {
                    row("More Information & Support", detail: "Ratings, support tickets and saved checkmarks",
                        symbol: "info.circle", indicator: "chevron.right")
                }
                .accessibilityIdentifier("settingsSupportTextleyCard")
            }
        }
        .formStyle(.grouped)
        .font(.system(size: 14))
        .buttonStyle(.plain)
    }

    private var versionText: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "Development"
        let build = info?["CFBundleVersion"] as? String
        return build.map { "Version \(version) (\($0))" } ?? "Version \(version)"
    }

    private func row(_ title: String, detail: String, symbol: String,
                     indicator: String = "arrow.up.right", clicked: Bool = false) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 16, weight: .medium))
                .frame(width: 24)
                .foregroundStyle(TextleyTheme.accent)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 14, weight: .semibold)).foregroundStyle(.primary)
                Text(detail).font(.system(size: 12)).foregroundStyle(.secondary)
            }
            Spacer(minLength: 8)
            Image(systemName: clicked ? "checkmark.circle.fill" : indicator)
                .foregroundStyle(TextleyTheme.accent)
                .accessibilityHidden(true)
        }
        .frame(minHeight: 40)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
