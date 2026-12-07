import SwiftUI

/// Achievements that arrived from the watch since you last looked. Shown in
/// a system sheet (glass on its own); the badges are content, not glass.
struct CelebrationView: View {
    let batch: CelebrationBatch
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    ForEach(Array(batch.achievements.enumerated()), id: \.element.id) { index, achievement in
                        VStack(spacing: 8) {
                            AchievementBadge(achievement: achievement, size: 72)
                                .scaleEffect(appeared || reduceMotion ? 1 : 0.4)
                                .opacity(appeared ? 1 : 0)
                                .animation(reduceMotion ? .easeIn(duration: 0.2)
                                           : .spring(duration: 0.5, bounce: 0.45).delay(Double(index) * 0.12),
                                           value: appeared)
                            Text(achievement.title)
                                .font(.title3.bold())
                            Text(achievement.detail)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
            }
            .navigationTitle(batch.achievements.count == 1 ? "New achievement" : "New achievements")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .onAppear { appeared = true }
    }
}

#Preview {
    CelebrationView(batch: CelebrationBatch(achievements: [
        Achievement.milestone(.level, at: 10), Achievement.milestone(.streak, at: 7)
    ].compactMap { $0 }))
}
