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
                    ForEach(0..<size, id: \.self) { index in
                        tick(for: index)
                            .offset(y: -radius + 7)
                            .rotationEffect(angle(for: index))
                    }
                    ForEach(Array(stride(from: 0, to: size, by: 10)), id: \.self) { index in
                        Text("\(index)")
                            .font(.system(size: 9, weight: .semibold, design: .rounded))
                            .foregroundStyle(.secondary)
                            .offset(y: -radius + 20)
                            .rotationEffect(angle(for: index))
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

    private func angle(for index: Int) -> Angle {
        .degrees(Double(index) / Double(size) * 360)
    }

    @ViewBuilder
    private func tick(for index: Int) -> some View {
        let major = index % 10 == 0
        let mid = index % 5 == 0
        Capsule()
            .fill(major ? tint : Color.secondary)
            .frame(width: major ? 2 : 1, height: major ? 8 : (mid ? 5 : 3))
    }

    #if targetEnvironment(simulator)
    private var simulatorFeelColor: Color {
        switch feel {
        case .silent: .clear
        case .warm(real: true): .orange
        case .warm(real: false): .orange.opacity(0.35)
        case .gate(real: true): .green
        case .gate(real: false): .yellow
        }
    }
    #endif
}

#Preview {
    DialView(number: 23, size: 60, tint: LockTier.forLevel(100).color, feel: .warm(real: true))
        .padding()
}
