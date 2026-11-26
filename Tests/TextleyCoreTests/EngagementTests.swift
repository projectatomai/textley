@testable import Textley
import XCTest

@MainActor
final class EngagementTests: XCTestCase {
    private var defaults: UserDefaults!
    private var suite: String!
    private let start = Date(timeIntervalSince1970: 1_800_000_000)
    private let day: TimeInterval = 24 * 60 * 60

    override func setUp() async throws {
        suite = "TextleyEngagementTests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suite)
    }

    override func tearDown() async throws {
        defaults.removePersistentDomain(forName: suite)
    }

    private func saves(_ count: Int, _ engagement: TextleyEngagement) {
        for _ in 0..<count { engagement.recordSuccessfulSave() }
    }

    func testMilestoneOfFiveSuccessfulSaves() {
        let engagement = TextleyEngagement(defaults: defaults)
        saves(4, engagement)
        XCTAssertFalse(engagement.hasPendingSupportReminder(now: start))
        XCTAssertFalse(engagement.claimSupportReminder(now: start))
        saves(1, engagement)
        XCTAssertTrue(engagement.claimSupportReminder(now: start))
        XCTAssertFalse(engagement.claimSupportReminder(now: start), "A claimed reminder cannot be shown twice")
    }

    func testReturnsAtMostOnceEverySevenDays() {
        let engagement = TextleyEngagement(defaults: defaults)
        saves(5, engagement)
        XCTAssertTrue(engagement.claimSupportReminder(now: start))
        saves(40, engagement)
        XCTAssertFalse(engagement.claimSupportReminder(now: start.addingTimeInterval(6 * day)))
        XCTAssertFalse(engagement.claimSupportReminder(now: start.addingTimeInterval(7 * day - 60)))
        XCTAssertTrue(engagement.claimSupportReminder(now: start.addingTimeInterval(7 * day)))
        XCTAssertFalse(engagement.claimSupportReminder(now: start.addingTimeInterval(8 * day)))
        XCTAssertTrue(TextleyEngagement(defaults: defaults).claimSupportReminder(now: start.addingTimeInterval(14 * day)),
                      "The last showing is remembered across launches")
    }

    func testOneClickDoesNotStopRemindersButAllFourDo() {
        let engagement = TextleyEngagement(defaults: defaults)
        saves(5, engagement)
        XCTAssertTrue(engagement.claimSupportReminder(now: start))
        XCTAssertFalse(engagement.recordClick(.feedback))
        XCTAssertTrue(engagement.hasPendingSupportReminder(now: start.addingTimeInterval(7 * day)))
        for action in [TextleyEngagement.Action.share, .support] {
            XCTAssertFalse(engagement.recordClick(action))
        }
        XCTAssertTrue(engagement.hasPendingSupportReminder(now: start.addingTimeInterval(7 * day)))
        XCTAssertTrue(engagement.recordClick(.apps), "The fourth action finishes the card")
        XCTAssertTrue(engagement.allActionsClicked)
        XCTAssertFalse(engagement.hasPendingSupportReminder(now: start.addingTimeInterval(30 * day)))
        let reloaded = TextleyEngagement(defaults: defaults)
        XCTAssertEqual(reloaded.clickedActions, Set(TextleyEngagement.Action.allCases), "Checkmarks persist")
        XCTAssertFalse(reloaded.hasPendingSupportReminder(now: start.addingTimeInterval(30 * day)))
    }

    func testOnlyEveryCheckmarkStopsTheReminder() {
        let engagement = TextleyEngagement(defaults: defaults)
        saves(5, engagement)
        XCTAssertTrue(engagement.claimSupportReminder(now: start))
        saves(100, engagement)
        XCTAssertTrue(TextleyEngagement(defaults: defaults).claimSupportReminder(now: start.addingTimeInterval(365 * day)))
    }

    func testReviewClickIsSeparateFromTheFourActions() {
        let engagement = TextleyEngagement(defaults: defaults)
        saves(5, engagement)
        engagement.recordReviewClick()
        XCTAssertTrue(TextleyEngagement(defaults: defaults).reviewClicked)
        XCTAssertTrue(engagement.hasPendingSupportReminder(now: start))
    }

    func testOldTipCheckmarkIsIgnored() {
        defaults.set(["feedback", "tip"], forKey: TextleyEngagement.clicksKey)
        XCTAssertEqual(TextleyEngagement(defaults: defaults).clickedActions, [.feedback])
    }

    func testDontShowAgainStopsTheCardAfterRelaunch() {
        let engagement = TextleyEngagement(defaults: defaults)
        saves(5, engagement)
        XCTAssertTrue(engagement.claimSupportReminder(now: start))
        engagement.dismissForever()
        XCTAssertFalse(engagement.claimSupportReminder(now: start.addingTimeInterval(8 * day)))
        let relaunched = TextleyEngagement(defaults: defaults)
        saves(50, relaunched)
        XCTAssertTrue(relaunched.dismissedForever)
        XCTAssertFalse(relaunched.hasPendingSupportReminder(now: start.addingTimeInterval(365 * day)))
    }

    func testSaveCountPersistsAndIsUncapped() {
        let engagement = TextleyEngagement(defaults: defaults)
        saves(250, engagement)
        XCTAssertEqual(TextleyEngagement(defaults: defaults).successfulSaves, 250)
    }
}
