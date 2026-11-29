import Foundation
import Observation

/// Counts successful saves and decides when the direct-download build shows the support card.
/// Follows Inkspring's reminder rule: after five saves, at most once every seven days, until every
/// one of the four support actions has been opened or the person chooses Don’t show again.
/// Later brings the card back after seven days.
@MainActor @Observable
final class TextleyEngagement {
    static let shared = TextleyEngagement()

    static let countKey = "textleySuccessfulSaves"
    static let clicksKey = "textleySupportClickedActions.v1"
    static let presentedAtKey = "textleySupportPresentedAt.v1"
    static let reviewClickedKey = "textleyReviewClicked.v1"
    static let dismissedKey = "textleySupportDismissedForever.v1"
    static let milestone = 5
    static let interval: TimeInterval = 7 * 24 * 60 * 60
    static let idleDelay: Duration = .seconds(11)

    static let website = URL(string: "https://textley.ai/")!
    static let feedbackURL = URL(string: "https://projectatom.ai/apps?app=textley#feedback")!
    static let ticketsURL = URL(string: "https://projectatom.ai/apps?app=textley#feedback")!
    static let volunteerURL = URL(string: "https://jobley.ai/volunteer/")!
    static let atomAppsURL = URL(string: "https://projectatom.ai/apps")!

    /// The four actions on the support card. Each keeps a saved checkmark once opened.
    enum Action: String, CaseIterable { case feedback, share, support, apps }

    private(set) var successfulSaves: Int
    private(set) var clickedActions: Set<Action>
    private(set) var reviewClicked: Bool
    private(set) var dismissedForever: Bool

    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        successfulSaves = max(0, defaults.integer(forKey: Self.countKey))
        clickedActions = Set((defaults.stringArray(forKey: Self.clicksKey) ?? []).compactMap(Action.init(rawValue:)))
        reviewClicked = defaults.bool(forKey: Self.reviewClickedKey)
        dismissedForever = defaults.bool(forKey: Self.dismissedKey)
    }

    var allActionsClicked: Bool { clickedActions.count == Action.allCases.count }

    /// Call only after a document was written to disk. Failed or cancelled saves never count.
    func recordSuccessfulSave() {
        successfulSaves = min(max(successfulSaves, defaults.integer(forKey: Self.countKey)), 1_000_000_000) + 1
        defaults.set(successfulSaves, forKey: Self.countKey)
    }

    func hasClicked(_ action: Action) -> Bool { clickedActions.contains(action) }

    /// Saves the checkmark. Returns true once all four actions have been opened.
    @discardableResult
    func recordClick(_ action: Action) -> Bool {
        clickedActions.insert(action)
        defaults.set(clickedActions.map(\.rawValue).sorted(), forKey: Self.clicksKey)
        return allActionsClicked
    }

    func recordReviewClick() {
        reviewClicked = true
        defaults.set(true, forKey: Self.reviewClickedKey)
    }

    /// Don’t show again: the card never appears on its own again.
    func dismissForever() {
        dismissedForever = true
        defaults.set(true, forKey: Self.dismissedKey)
    }

    func hasPendingSupportReminder(now: Date = .now) -> Bool {
        guard successfulSaves >= Self.milestone, !allActionsClicked, !dismissedForever else { return false }
        let last = defaults.double(forKey: Self.presentedAtKey)
        return last == 0 || now.timeIntervalSince1970 - last >= Self.interval
    }

    /// Claims the reminder before it is presented so two windows cannot show it twice.
    func claimSupportReminder(now: Date = .now) -> Bool {
        guard hasPendingSupportReminder(now: now) else { return false }
        defaults.set(now.timeIntervalSince1970, forKey: Self.presentedAtKey)
        return true
    }
}
