//
//  ActivityFeedView.swift
//  Beatroo
//
//  Activity feed showing friend actions
//

import SwiftUI

struct ActivityFeedView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text("Activity Feed")
                    .font(.title)
                    .foregroundColor(.white)
                
                Text("Coming soon - See friend ratings, follows, and achievements")
                    .font(.body)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

#Preview {
    ActivityFeedView()
        .preferredColorScheme(.dark)
}

