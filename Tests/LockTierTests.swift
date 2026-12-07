import Foundation
import Testing
@testable import CrownLock

struct LockTierTests {
    @Test func thereAreOneHundredUniqueTiers() {
        #expect(LockTier.count == 100)
        #expect(Set(LockTier.allCases.map(\.name)).count == 100)
    }

    @Test func tiersCoverTenLevelsEach() {
        #expect(LockTier.forLevel(1).name == "Tin")
        #expect(LockTier.forLevel(10).name == "Tin")
        #expect(LockTier.forLevel(11).name == "Lead")
        #expect(LockTier.forLevel(151).name == "Silver")
        #expect(LockTier.forLevel(611).name == "Diamond")
        #expect(LockTier.forLevel(990).name == "Mythic")
    }

    @Test func vaultNeverEnds() {
        #expect(LockTier.forLevel(991) == .last)
        #expect(LockTier.forLevel(50_000) == .last)
        #expect(LockTier.last.name == "Vault")
        #expect(LockTier.last.levelCount == nil)
        #expect(LockTier.forLevel(990).levelCount == 10)
    }

    @Test func savesAsItsNumber() throws {
        let data = try JSONEncoder().encode(LockTier.forLevel(25))
        #expect(String(decoding: data, as: UTF8.self) == "3")
        #expect(try JSONDecoder().decode(LockTier.self, from: data) == .forLevel(25))
        #expect(try JSONDecoder().decode(LockTier.self, from: Data("500".utf8)) == .last)
    }
}
