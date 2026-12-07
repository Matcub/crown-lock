import Foundation

/// Achievements earned on the other device, waiting to be celebrated.
struct CelebrationBatch: Identifiable, Equatable, Sendable {
    let id = UUID()
    let achievements: [Achievement]
}
