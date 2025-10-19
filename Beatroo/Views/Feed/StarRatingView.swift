//
//  StarRatingView.swift
//  Beatroo
//
//  Reusable star rating component
//

import SwiftUI

struct StarRatingView: View {
    @Binding var rating: Int
    var maxRating: Int = 5
    var size: CGFloat = 30
    var fillColor: Color = .yellow
    var emptyColor: Color = .gray.opacity(0.3)
    var interactive: Bool = true
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(1...maxRating, id: \.self) { index in
                Image(systemName: index <= rating ? "star.fill" : "star")
                    .font(.system(size: size))
                    .foregroundColor(index <= rating ? fillColor : emptyColor)
                    .onTapGesture {
                        if interactive {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                                rating = index
                            }
                        }
                    }
            }
        }
    }
}

#Preview {
    VStack(spacing: 30) {
        StarRatingView(rating: .constant(3))
        StarRatingView(rating: .constant(5), size: 40)
        StarRatingView(rating: .constant(2), interactive: false)
    }
    .preferredColorScheme(.dark)
}

