import SwiftUI

struct ContentView: View {
    @State private var count = 0

    var body: some View {
        VStack(spacing: 16) {
            Text("__TITLE__").font(.title)
            Button("Count: \(count)") { count += 1 }
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
