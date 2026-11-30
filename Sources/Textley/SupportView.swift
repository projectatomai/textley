import AppKit
import SwiftUI

/// The Ratings & Support card. Shown automatically as a sheet on the editor after saves
/// (Inkspring's rule), or opened from Settings and the Help menu.
struct SupportView: View {
    static let size = CGSize(width: 600, height: 780)
    static let website = TextleyEngagement.website
    static let feedback = TextleyEngagement.feedbackURL
    static let tickets = TextleyEngagement.ticketsURL

    let engagement: TextleyEngagement
    var isAutomatic = false
    var dismissTitle = "Back to Settings"
    let dismiss: () -> Void

    @State private var shareAnchor = NSView()

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header.padding(.bottom, 22)
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    actions
                    status
                }
                .padding(.trailing, 2)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.automatic)
            Divider().padding(.top, 14)
            footer.padding(.top, 18)
        }
        .padding(30)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(TextleyTheme.canvas)
        .tint(TextleyTheme.accent)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("textleySupportCard")
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 16) {
            Image(nsImage: NSApp.applicationIconImage)
                .resizable()
                .scaledToFit()
                .frame(width: 64, height: 64)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 7) {
                Text(isAutomatic ? "YOUR DOCUMENT, SAVED" : "SUPPORT")
                    .font(.system(size: 12, weight: .bold))
                    .tracking(1.4)
                    .foregroundStyle(.secondary)
                Text("Free software.\nSupported by people.")
                    .font(.system(size: 28, weight: .semibold, design: .serif))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
            }
            Spacer(minLength: 0)
            Button(action: dismiss) {
                Image(systemName: "xmark")
                    .font(.system(size: 13, weight: .semibold))
                    .frame(width: 34, height: 34)
                    .textleyGlassSurface(Circle(), interactive: true)
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Close support message")
        }
    }

    private var actions: some View {
        TextleyGlassGroup(spacing: 5) {
            VStack(spacing: 10) {
                Button { visit(.feedback, TextleyEngagement.feedbackURL) } label: {
                    row("Send Feedback", detail: "Help shape what comes next",
                        symbol: "bubble.left.and.bubble.right", action: .feedback)
                }
                Button(action: share) {
                    row("Share Textley", detail: "Help others discover a fast, native Mac editor",
                        symbol: "square.and.arrow.up", action: .share)
                }
                .background(SupportShareAnchor(view: shareAnchor))
                Button { visit(.support, TextleyEngagement.ticketsURL) } label: {
                    row("Get support", detail: "Questions, bugs and feedback. We read every note",
                        symbol: "headphones", action: .support)
                }
                Link(destination: TextleyEngagement.volunteerURL) {
                    Label("Help build Project ATOM", systemImage: "hands.sparkles")
                }
                Button { visit(.apps, TextleyEngagement.atomAppsURL) } label: {
                    row("More Free Apps from Project ATOM", detail: "Every one is a Project ATOM project",
                        symbol: "square.grid.2x2", action: .apps)
                }
            }
            .buttonStyle(.plain)
        }
    }

    private var status: some View {
        Text(statusText)
            .font(.system(size: 12))
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var statusText: String {
        let opened = engagement.clickedActions.count
        let total = TextleyEngagement.Action.allCases.count
        if engagement.allActionsClicked { return "Thank you. You’ve opened all four, so reminders are done." }
        return "Checkmarks show which buttons you’ve opened (\(opened) of \(total))."
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Every editing feature is free.\nNo account, no trial, nothing to unlock.")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 12) {
                if isAutomatic {
                    Button {
                        engagement.dismissForever()
                        dismiss()
                    } label: {
                        Text("Don’t show again")
                            .font(.callout.weight(.medium))
                            .foregroundStyle(.secondary)
                            .frame(minHeight: 36)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("textleySupportDontShowAgain")
                    .fixedSize()
                }
                Spacer(minLength: 24)
                Button(action: dismiss) {
                    Text(dismissTitle)
                        .font(.callout.weight(.semibold))
                        .padding(.horizontal, 22)
                        .frame(minHeight: 40)
                        .textleyGlassSurface(Capsule(), tint: TextleyTheme.accent.opacity(0.42), interactive: true)
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .keyboardShortcut(.cancelAction)
                .fixedSize()
            }
        }
    }

    private func visit(_ action: TextleyEngagement.Action, _ url: URL) {
        let finished = engagement.recordClick(action)
        NSWorkspace.shared.open(url)
        if finished, isAutomatic { dismiss() }
    }

    private func share() {
        engagement.recordClick(.share)
        SupportSharing.shared.present(from: shareAnchor)
    }

    private func row(_ title: String, detail: String, symbol: String,
                     action: TextleyEngagement.Action? = nil) -> some View {
        let clicked = action.map(engagement.hasClicked) ?? false
        return HStack(spacing: 14) {
            Image(systemName: symbol)
                .font(.system(size: 20, weight: .medium))
                .frame(width: 30)
                .foregroundStyle(TextleyTheme.accent)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.system(size: 15, weight: .semibold))
                Text(detail).font(.system(size: 13)).foregroundStyle(.secondary)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            Image(systemName: clicked ? "checkmark.circle.fill" : "arrow.up.right")
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(TextleyTheme.accent)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, minHeight: 58, alignment: .leading)
        .textleyGlassSurface(RoundedRectangle(cornerRadius: 15), tint: TextleyTheme.accent.opacity(0.12), interactive: true)
        .contentShape(.rect(cornerRadius: 15))
        .accessibilityElement(children: .combine)
        .accessibilityValue(clicked ? Text("Previously opened") : Text(""))
    }
}

private struct SupportShareAnchor: NSViewRepresentable {
    let view: NSView
    func makeNSView(context: Context) -> NSView { view }
    func updateNSView(_ nsView: NSView, context: Context) {}
}

/// Keeps the share picker alive while it is on screen.
@MainActor
private final class SupportSharing: NSObject, NSSharingServicePickerDelegate {
    static let shared = SupportSharing()
    private var picker: NSSharingServicePicker?

    func present(from anchor: NSView) {
        let picker = NSSharingServicePicker(items: [TextleyEngagement.website])
        picker.delegate = self
        self.picker = picker
        picker.show(relativeTo: anchor.bounds, of: anchor, preferredEdge: .minY)
    }

    nonisolated func sharingServicePicker(_ sharingServicePicker: NSSharingServicePicker,
                                          didChoose service: NSSharingService?) {
        Task { @MainActor in self.picker = nil }
    }
}
