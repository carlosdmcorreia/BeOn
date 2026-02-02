import SwiftUI

struct HeaderSection: View {
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: "brain.head.profile")
                    .font(.title2)
                    .foregroundColor(.blue)
                Text("Deep Focus")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
            }
            Text("Time to enter your flow state")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .fontWeight(.medium)
        }
    }
}
