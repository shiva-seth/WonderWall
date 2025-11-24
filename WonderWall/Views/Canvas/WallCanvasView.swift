//
//  WallCanvasView.swift
//  WonderWall
//
//  Created by Shiva Seth on 24/11/25.
//
// WallCanvasView.swift

import SwiftUI

struct WallCanvasView: View {
    @EnvironmentObject var backend: BackendService
    @Environment(\.dismiss) var dismiss
    
    let wall: Wall
    
    @State private var scale: CGFloat = 1.0
    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero
    
    @State private var showAddPost = false
    @State private var showChat = false
    @State private var selectedPost: Post?
    
    @GestureState private var magnifyBy = 1.0
    
    var posts: [Post] {
        backend.getPosts(wallId: wall.id)
    }
    
    var remainingPosts: Int {
        guard let userId = backend.currentUser?.id else { return 0 }
        return backend.getRemainingPosts(userId: userId, wallId: wall.id)
    }
    
    var body: some View {
        ZStack {
            // Canvas Background
            Color(hex: "FFF9F0")
                .ignoresSafeArea()
            
            // Canvas Content
            GeometryReader { geometry in
                ZStack {
                    // Grid Pattern
                    CanvasGridPattern()
                        .opacity(0.1)
                    
                    // Posts
                    ForEach(posts) { post in
                        PostView(post: post, onTap: {
                            selectedPost = post
                        })
                        .offset(x: post.x * scale, y: post.y * scale)
                        .rotationEffect(.degrees(post.rotation))
                        .scaleEffect(scale)
                    }
                }
                .frame(width: geometry.size.width * 3, height: geometry.size.height * 3)
                .offset(x: offset.width, y: offset.height)
                .scaleEffect(magnifyBy)
                .gesture(
                    MagnificationGesture()
                        .updating($magnifyBy) { value, state, _ in
                            state = value
                        }
                        .onEnded { value in
                            scale *= value
                            scale = min(max(scale, 0.5), 3.0)
                        }
                )
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            offset = CGSize(
                                width: lastOffset.width + value.translation.width,
                                height: lastOffset.height + value.translation.height
                            )
                        }
                        .onEnded { _ in
                            lastOffset = offset
                        }
                )
            }
            
            // Top Bar
            VStack {
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.title3.bold())
                            .foregroundColor(.primary)
                            .padding(12)
                            .background(Color.white.opacity(0.95))
                            .clipShape(Circle())
                            .shadow(color: Color.black.opacity(0.1), radius: 5)
                    }
                    
                    VStack(spacing: 4) {
                        Text(wall.name)
                            .font(.headline)
                        Text("\(remainingPosts)/3 posts left today")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.white.opacity(0.95))
                    .cornerRadius(20)
                    .shadow(color: Color.black.opacity(0.1), radius: 5)
                    
                    Spacer()
                    
                    Button {
                        showChat = true
                    } label: {
                        Image(systemName: "message.fill")
                            .font(.title3)
                            .foregroundColor(.primary)
                            .padding(12)
                            .background(Color.white.opacity(0.95))
                            .clipShape(Circle())
                            .shadow(color: Color.black.opacity(0.1), radius: 5)
                    }
                }
                .padding()
                
                Spacer()
            }
            
            // Add Post Button
            VStack {
                Spacer()
                
                HStack {
                    Spacer()
                    
                    Button {
                        if remainingPosts > 0 {
                            showAddPost = true
                        }
                    } label: {
                        Image(systemName: "plus")
                            .font(.title2.bold())
                            .foregroundColor(.white)
                            .frame(width: 60, height: 60)
                            .background(
                                LinearGradient(
                                    colors: remainingPosts > 0 ?
                                        [Color(hex: "FF9A9E"), Color(hex: "FAD0C4")] :
                                        [Color.gray, Color.gray.opacity(0.7)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .clipShape(Circle())
                            .shadow(color: Color.black.opacity(0.2), radius: 10, x: 0, y: 5)
                    }
                    .disabled(remainingPosts == 0)
                }
                .padding()
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showAddPost) {
            AddPostView(wall: wall)
        }
        .sheet(item: $selectedPost) { post in
            PostDetailView(post: post)
        }
        .sheet(isPresented: $showChat) {
            WallChatView(wall: wall)
        }
    }
}

// MARK: - Canvas Grid Pattern
struct CanvasGridPattern: View {
    var body: some View {
        GeometryReader { geometry in
            Path { path in
                let spacing: CGFloat = 50
                
                // Vertical lines
                for x in stride(from: 0, through: geometry.size.width, by: spacing) {
                    path.move(to: CGPoint(x: x, y: 0))
                    path.addLine(to: CGPoint(x: x, y: geometry.size.height))
                }
                
                // Horizontal lines
                for y in stride(from: 0, through: geometry.size.height, by: spacing) {
                    path.move(to: CGPoint(x: 0, y: y))
                    path.addLine(to: CGPoint(x: geometry.size.width, y: y))
                }
            }
            .stroke(Color.gray.opacity(0.3), lineWidth: 0.5)
        }
    }
}

// MARK: - Post View
struct PostView: View {
    @EnvironmentObject var backend: BackendService
    let post: Post
    let onTap: () -> Void
    
    @State private var dragOffset: CGSize = .zero
    @State private var currentRotation: Double = 0
    
    var body: some View {
        Button(action: onTap) {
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
            .frame(width: 200, height: 200)
            .shadow(color: Color.black.opacity(0.15), radius: 8, x: 0, y: 4)
        }
        .offset(dragOffset)
        .rotationEffect(.degrees(currentRotation))
        .gesture(
            DragGesture()
                .onChanged { value in
                    dragOffset = value.translation
                }
                .onEnded { value in
                    let newX = post.x + value.translation.width
                    let newY = post.y + value.translation.height
                    
                    Task {
                        try? await backend.updatePostPosition(
                            postId: post.id,
                            x: newX,
                            y: newY,
                            rotation: post.rotation + currentRotation
                        )
                    }
                    
                    dragOffset = .zero
                    currentRotation = 0
                }
        )
        .gesture(
            RotationGesture()
                .onChanged { value in
                    currentRotation = value.degrees
                }
        )
    }
}

// MARK: - Photo Post View
struct PhotoPostView: View {
    let post: Post
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 15)
                .fill(Color.white)
            
            VStack(spacing: 0) {
                // Photo placeholder
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "FFB6C1"), Color(hex: "FFC0CB")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(height: 150)
                    .overlay(
                        Image(systemName: "photo")
                            .font(.system(size: 40))
                            .foregroundColor(.white.opacity(0.7))
                    )
                    .padding(8)
                
                if let caption = post.caption, !caption.isEmpty {
                    Text(caption)
                        .font(.caption)
                        .foregroundColor(.primary)
                        .lineLimit(2)
                        .padding(.horizontal, 8)
                        .padding(.bottom, 8)
                }
            }
        }
    }
}

// MARK: - Voice Note Post View
struct VoiceNotePostView: View {
    let post: Post
    
    var body: some View {
        RoundedRectangle(cornerRadius: 15)
            .fill(
                LinearGradient(
                    colors: [Color(hex: "A8E6CF"), Color(hex: "7FD8BE")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay(
                VStack(spacing: 12) {
                    Image(systemName: "waveform")
                        .font(.system(size: 50))
                        .foregroundColor(.white)
                    
                    Text("\(Int(post.voiceNoteDuration ?? 10))s")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Image(systemName: "play.circle.fill")
                        .font(.title)
                        .foregroundColor(.white.opacity(0.9))
                }
            )
    }
}

// MARK: - Text Note Post View
struct TextNotePostView: View {
    let post: Post
    
    var body: some View {
        RoundedRectangle(cornerRadius: 15)
            .fill(Color(hex: post.textColor ?? "FFD3B6"))
            .overlay(
                VStack {
                    Text(post.textContent ?? "")
                        .font(.custom(post.textFont?.fontName ?? "Avenir", size: 18))
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.center)
                        .padding()
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(Color.black.opacity(0.1), lineWidth: 1)
            )
    }
}

// MARK: - Doodle Post View
struct DoodlePostView: View {
    let post: Post
    
    var body: some View {
        RoundedRectangle(cornerRadius: 15)
            .fill(Color.white)
            .overlay(
                Image(systemName: "scribble")
                    .font(.system(size: 60))
                    .foregroundColor(Color(hex: "FFAAA5").opacity(0.7))
            )
    }
}

// MARK: - GIF Post View
struct GifPostView: View {
    let post: Post
    
    var body: some View {
        RoundedRectangle(cornerRadius: 15)
            .fill(
                LinearGradient(
                    colors: [Color(hex: "D4A5FF"), Color(hex: "C88FFF")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay(
                VStack(spacing: 12) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 50))
                        .foregroundColor(.white)
                    
                    Text("GIF")
                        .font(.headline.bold())
                        .foregroundColor(.white)
                }
            )
    }
}
