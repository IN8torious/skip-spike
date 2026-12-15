import SwiftUI

/// Slate-like glass card face for the Skip spike: diamond mark, engine
/// state read from Rust, one toggle, one heartbeat counter.
struct ContentView: View {
    @State private var active = false
    @State private var beats: Int64 = 0
    @State private var version = "…"
    @State private var loadError: String?

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.05, green: 0.07, blue: 0.14),
                         Color(red: 0.13, green: 0.10, blue: 0.24)],
                startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            VStack(spacing: 22) {
                // Diamond slab mark, drawn — square on point, resident dot.
                ZStack {
                    Rectangle()
                        .fill(Color.white.opacity(0.14))
                        .frame(width: 84, height: 84)
                        .rotationEffect(.degrees(45))
                        .overlay(
                            Rectangle()
                                .stroke(Color.white.opacity(0.55), lineWidth: 1.5)
                                .frame(width: 84, height: 84)
                                .rotationEffect(.degrees(45)))
                    Text("S")
                        .font(.system(size: 44, weight: .bold, design: .serif))
                        .foregroundStyle(.white)
                    Circle()
                        .fill(active ? Color.green : Color.gray)
                        .frame(width: 12, height: 12)
                        .offset(x: 52, y: -52)
                }
                .frame(height: 130)

                Text("SKIP SPIKE")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)
                Text("Rust engine · Swift face · Compose render")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.7))

                VStack(spacing: 10) {
                    Text(active ? "Engine Active" : "Engine Idle")
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text("Heartbeats in Rust: \(beats)")
                        .foregroundStyle(.white.opacity(0.85))
                    Text(version)
                        .font(.caption.monospaced())
                        .foregroundStyle(.white.opacity(0.6))
                    if let loadError {
                        Text("Rust load failed: \(loadError)")
                            .font(.caption)
                            .foregroundStyle(.red)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(20)
                .frame(maxWidth: .infinity)
                .background(Color.white.opacity(0.10))
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .overlay(RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.white.opacity(0.25), lineWidth: 1))

                HStack(spacing: 14) {
                    Button(active ? "Stop" : "Initialize") {
                        active = RustEngine.shared.toggle()
                        beats = RustEngine.shared.heartbeat()
                    }
                    .buttonStyle(.borderedProminent)

                    Button("Heartbeat") {
                        beats = RustEngine.shared.heartbeat()
                    }
                    .buttonStyle(.bordered)
                }
            }
            .padding(24)
        }
        .task {
            version = RustEngine.shared.version()
            loadError = RustEngine.shared.loadError
            beats = RustEngine.shared.heartbeat()
        }
    }
}
