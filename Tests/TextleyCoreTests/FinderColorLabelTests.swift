import Foundation
import XCTest
@testable import Textley
import TextleyCore

final class FinderColorLabelTests: XCTestCase {
    func testColorLabelsPreserveNamedTagsAndSurviveSave() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: root) }

        let note = root.appendingPathComponent("Note.md")
        let original = Data("Draft".utf8)
        try original.write(to: note)
        try (note as NSURL).setResourceValue(["Review"], forKey: .tagNamesKey)

        try FinderColorLabel.red.toggle(at: note)
        try FinderColorLabel.purple.toggle(at: note)
        XCTAssertEqual(FinderColorLabel.colors(at: note), [.red, .purple])

        let edited = Data("Ready".utf8)
        try TextFileAccess.write(edited, to: note, replacing: original)
        XCTAssertEqual(try TextFileAccess.read(note), edited)
        XCTAssertEqual(FinderColorLabel.colors(at: note), [.red, .purple])

        try FinderColorLabel.red.toggle(at: note)
        XCTAssertEqual(FinderColorLabel.standardColors(at: note), [.purple])
        let freshNote = URL(fileURLWithPath: note.path)
        let names = try freshNote.resourceValues(forKeys: [.tagNamesKey]).tagNames
        XCTAssertEqual(Set(names ?? []), Set(["Review", FinderColorLabel.purple.name]))
    }

    func testVaultSnapshotReflectsFinderFileAndFolderTags() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let folder = root.appendingPathComponent("Archive", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }

        let note = folder.appendingPathComponent("Note.md")
        try Data("Notes".utf8).write(to: note)
        XCTAssertEqual(FolderEntry.list(root).first?.finderColors, [])

        try (folder as NSURL).setResourceValue([FinderColorLabel.blue.name], forKey: .tagNamesKey)
        try (note as NSURL).setResourceValue([FinderColorLabel.green.name], forKey: .tagNamesKey)
        let entry = try XCTUnwrap(FolderEntry.list(root).first)
        XCTAssertEqual(entry.finderColors, [.blue])
        XCTAssertEqual(entry.children?.first?.finderColors, [.green])
    }
}
