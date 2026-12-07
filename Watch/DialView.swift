import SwiftUI

/// A combination-lock dial that rotates so the current number sits under
/// the marker at the top.
struct DialView: View {
    let number: Int
    let size: Int
    let tint: Color
    let feel: LockGame.Feel

    var body: some View {
        GeometryReader { geo in
            let diameter = min(geo.size.width, geo.size.height)
            let radius = diameter / 2

            ZStack {
                Circle()
                    .fill(.gray.opacity(0.18))

                ZStack {
                    ForEach(0..<size, id: \.self) { i in
                        tick(for: i)
                            .offset(y: -radius + 7)
                            .rotationEffect(angle(for: i))
                    }
                    ForEach(Array(stride(from: 0, to: size, by: 10)), id: \.self) { i in
                        Text("\(i)")
                            .font(.system(size: 9, weight: .semibold, design: .rounded))
                            .foregroundStyle(.secondary)
                            .offset(y: -radius + 20)
                            .rotationEffect(angle(for: i))
                    }
                }
                .rotationEffect(-angle(for: number))

                Text("\(number)")
                    .font(.system(size: 30, weight: .bold, design: .rounded).monospacedDigit())
                    .contentTransition(.numericText())

                Image(systemName: "arrowtriangle.down.fill")
                    .font(.system(size: 9))
                    .foregroundStyle(tint)
                    .offset(y: -radius - 5)

                #if targetEnvironment(simulator)
                // The simulator can't play haptics, so show what you'd feel.
                Circle()
                    .stroke(simulatorFeelColor, lineWidth: 3)
                #endif
            }
            .frame(width: diameter, height: diameter)
            .position(x: geo.size.width / 2, y: geo.size.height / 2)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityElement()
        .accessibilityLabel("Dial at \(number)")
    }

    private func angle(for i: Int) -> Angle {
        .degrees(Double(i) / Double(size) * 360)
    }

    @ViewBuilder
    private func tick(for i: Int) -> some View {
        let major = i % 10 == 0
        let mid = i % 5 == 0
        Capsule()
            .fill(major ? tint : Color.secondary)
            .frame(width: major ? 2 : 1, height: major ? 8 : (mid ? 5 : 3))
    }

    #if targetEnvironment(simulator)
    private var simulatorFeelColor: Color {
        switch feel {
        case .silent: .clear
        case .warm: .orange.opacity(0.6)
        case .gate: .green
        }
    }
    #endif
}

#Preview {
    DialView(number: 23, size: 60, tint: LockTier.forLevel(100).color, feel: .warm)
        .padding()
}
