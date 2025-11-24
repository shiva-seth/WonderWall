//
//  HomeView.swift
//  WonderWall
//
//  Created by Shiva Seth on 24/11/25.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var backend: BackendService
    @State private var showCreateWall = false
    
    var userWalls: [Wall] {
        guard let userId = backend.currentUser?.id else { return [] }
        return backend.getWalls(userId: userId)
            .sorted { $0.lastActivityAt > $1.lastActivityAt }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    colors: [Color(hex: "FFF5F7"), Color(hex: "F0F4FF")],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Header
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Your Walls")
                                    .font(.system(size: 32, weight: .bold, design: .rounded))
                                Text("\(userWalls.count) active walls")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            Button {
                                showCreateWall = true
                            } label: {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 32))
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [Color(hex: "FF9A9E"), Color(hex: "FAD0C4")],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top, 20)
                        
                        if userWalls.isEmpty {
                            EmptyWallsView(showCreateWall: $showCreateWall)
                        } else {
                            LazyVGrid(columns: [
                                GridItem(.flexible(), spacing: 16),
                                GridItem(.flexible(), spacing: 16)
                            ], spacing: 16) {
                                ForEach(userWalls) { wall in
                                    NavigationLink(destination: WallCanvasView(wall: wall)) {
                                        WallCard(wall: wall)
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    .padding(.bottom, 20)
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showCreateWall) {
                CreateWallView()
            }
        }
    }
}

// MARK: - Wall Card
struct WallCard: View {
    @EnvironmentObject var backend: BackendService
    let wall: Wall
    
    var recentPosts: [Post] {
        backend.getPosts(wallId: wall.id)
            .sorted { $0.createdAt > $1.createdAt }
            .prefix(5)
            .map { $0 }
    }
    
    var members: [User] {
        backend.getWallMembers(wall: wall)
    }
    
    var unreadCount: Int {
        guard let userId = backend.currentUser?.id else { return 0 }
        return backend.getNotifications(userId: userId)
            .filter { $0.relatedWallId == wall.id && !$0.isRead }
            .count
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Preview Grid
            ZStack {
                RoundedRectangle(cornerRadius: 15)
                    .fill(Color.white.opacity(0.8))
                    .frame(height: 140)
                
                if recentPosts.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "photo.stack")
                            .font(.system(size: 40))
                            .foregroundColor(.secondary.opacity(0.5))
                        Text("No posts yet")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                } else {
                    LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: 4),
                        GridItem(.flexible(), spacing: 4)
                    ], spacing: 4) {
                        ForEach(recentPosts.prefix(4)) { post in
                            PostThumbnail(post: post)
                        }
                    }
                    .padding(8)
                }
                
                if unreadCount > 0 {
                    VStack {
                        HStack {
                            Spacer()
                            Circle()
                                .fill(Color.red)
                                .frame(width: 24, height: 24)
                                .overlay(
                                    Text("\(unreadCount)")
                                        .font(.caption2.bold())
                                        .foregroundColor(.white)
                                )
                                .padding(8)
                        }
                        Spacer()
                    }
                }
            }
            
            // Wall Info
            VStack(alignment: .leading, spacing: 6) {
                Text(wall.name)
                    .font(.headline)
                    .foregroundColor(.primary)
                    .lineLimit(1)
                
                // Member Avatars
                HStack(spacing: -8) {
                    ForEach(members.prefix(4)) { member in
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Color(hex: "FFB6C1"), Color(hex: "FFC0CB")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 28, height: 28)
                            .overlay(
                                Text(String(member.name.prefix(1)))
                                    .font(.caption2.bold())
                                    .foregroundColor(.white)
                            )
                            .overlay(
                                Circle()
                                    .stroke(Color.white, lineWidth: 2)
                            )
                    }
                    
                    if members.count > 4 {
                        Circle()
                            .fill(Color.secondary.opacity(0.3))
                            .frame(width: 28, height: 28)
                            .overlay(
                                Text("+\(members.count - 4)")
                                    .font(.caption2.bold())
                                    .foregroundColor(.secondary)
                            )
                    }
                }
            }
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4)
    }
}

// MARK: - Post Thumbnail
struct PostThumbnail: View {
    let post: Post
    
    var body: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(backgroundColor)
            .frame(height: 60)
            .overlay(
                Group {
                    switch post.type {
                    case .photo:
                        Image(systemName: "photo")
                            .foregroundColor(.white)
                    case .voiceNote:
                        Image(systemName: "waveform")
                            .foregroundColor(.white)
                    case .textNote:
                        Image(systemName: "text.quote")
                            .foregroundColor(.white)
                    case .doodle:
                        Image(systemName: "scribble")
                            .foregroundColor(.white)
                    case .gif:
                        Image(systemName: "sparkles")
                            .foregroundColor(.white)
                    }
                }
            )
    }
    
    var backgroundColor: Color {
        switch post.type {
        case .photo: return Color(hex: "FF9A9E")
        case .voiceNote: return Color(hex: "A8E6CF")
        case .textNote: return Color(hex: "FFD3B6")
        case .doodle: return Color(hex: "FFAAA5")
        case .gif: return Color(hex: "D4A5FF")
        }
    }
}

// MARK: - Empty Walls View
struct EmptyWallsView: View {
    @Binding var showCreateWall: Bool
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "rectangle.3.group")
                .font(.system(size: 80))
                .foregroundColor(.secondary.opacity(0.5))
            
            Text("No walls yet")
                .font(.title2.bold())
                .foregroundColor(.primary)
            
            Text("Create your first wall and start\nsharing memories with friends!")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button {
                showCreateWall = true
            } label: {
                Text("Create Your First Wall")
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 30)
                    .padding(.vertical, 15)
                    .background(
                        LinearGradient(
                            colors: [Color(hex: "FF9A9E"), Color(hex: "FAD0C4")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(25)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
