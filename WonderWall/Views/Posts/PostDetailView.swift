//
//  PostDetailView.swift
//  WonderWall
//
//  Created by Shiva Seth on 24/11/25.
//

import SwiftUI

struct PostDetailView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var backend: BackendService
    
    let post: Post
    
    @State private var showDeleteConfirmation = false
    
    var creator: User? {
        backend.users.first { $0.id == post.creatorId }
    }
    
    var reactions: [Reaction] {
        backend.getReactions(postId: post.id)
    }
    
    var canDelete: Bool {
        backend.currentUser?.id == post.creatorId
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "FFF5F7").ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Post Preview
                        ZStack {
                            switch post.type {
                            case .photo:
                                PhotoPostView(post: post)
                            case .voiceNote:
                                VoiceNotePostView(post: post)
                            case .textNote:
                                TextNotePostView(post: post)
                            case .doodle:
                                DoodlePostView(post: post)
                            case .gif:
                                GifPostView(post: post)
                            }
                        }
                        .frame(width: 250, height: 250)
                        .shadow(color: Color.black.opacity(0.15), radius: 8, x: 0, y: 4)
                        
                        // Creator Info
                        if let creator = creator {
                            HStack(spacing: 12) {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [Color(hex: "FFB6C1"), Color(hex: "FFC0CB")],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 40, height: 40)
                                    .overlay(
                                        Text(String(creator.name.prefix(1)))
                                            .font(.headline)
                                            .foregroundColor(.white)
                                    )
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(creator.name)
                                        .font(.headline)
                                    Text(post.createdAt, style: .relative)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(15)
                            .padding(.horizontal)
                        }
                        
                        // Reactions
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Reactions")
                                .font(.headline)
                                .padding(.horizontal)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(["❤️", "😂", "🔥", "👏", "🎉", "✨"], id: \.self) { emoji in
                                        ReactionButton(emoji: emoji, post: post)
                                    }
                                }
                                .padding(.horizontal)
                            }
                            
                            if !reactions.isEmpty {
                                VStack(spacing: 8) {
                                    ForEach(reactions) { reaction in
                                        if let user = backend.users.first(where: { $0.id == reaction.userId }) {
                                            HStack {
                                                Text(reaction.emoji)
                                                    .font(.title3)
                                                Text(user.name)
                                                    .font(.subheadline)
                                                Spacer()
                                            }
                                            .padding(.horizontal)
                                        }
                                    }
                                }
                                .padding(.vertical, 8)
                            }
                        }
                        
                        // Delete Button
                        if canDelete {
                            Button {
                                showDeleteConfirmation = true
                            } label: {
                                Text("Delete Post")
                                    .foregroundColor(.red)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.red.opacity(0.1))
                                    .cornerRadius(15)
                            }
                            .padding(.horizontal)
                        }
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("Post Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .confirmationDialog("Delete this post?", isPresented: $showDeleteConfirmation) {
                Button("Delete", role: .destructive) {
                    Task {
                        try? await backend.deletePost(postId: post.id)
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Reaction Button
struct ReactionButton: View {
    @EnvironmentObject var backend: BackendService
    let emoji: String
    let post: Post
    
    @State private var isAdding = false
    
    var hasReacted: Bool {
        guard let userId = backend.currentUser?.id else { return false }
        return backend.getReactions(postId: post.id)
            .contains { $0.userId == userId && $0.emoji == emoji }
    }
    
    var body: some View {
        Button {
            addReaction()
        } label: {
            Text(emoji)
                .font(.system(size: 30))
                .padding(12)
                .background(hasReacted ? Color(hex: "FF9A9E").opacity(0.2) : Color.white)
                .clipShape(Circle())
                .overlay(
                    Circle()
                        .stroke(hasReacted ? Color(hex: "FF9A9E") : Color.clear, lineWidth: 2)
                )
        }
        .disabled(isAdding)
    }
    
    private func addReaction() {
        isAdding = true
        Task {
            try? await backend.addReaction(postId: post.id, emoji: emoji)
            isAdding = false
        }
    }
}
