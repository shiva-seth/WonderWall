//
//  Services.swift
//  WonderWall
//
//  Created by Shiva Seth on 24/11/25.
//

import Foundation
import Combine

// MARK: - Mock Backend Service
class BackendService: ObservableObject {
    static let shared = BackendService()
    
    @Published var currentUser: User?
    @Published var users: [User] = []
    @Published var walls: [Wall] = []
    @Published var posts: [Post] = []
    @Published var friendships: [Friendship] = []
    @Published var friendRequests: [FriendRequest] = []
    @Published var reactions: [Reaction] = []
    @Published var notifications: [AppNotification] = []
    @Published var dailyCounters: [DailyPostCounter] = []
    @Published var chatMessages: [ChatMessage] = []
    
    private init() {
        loadMockData()
    }
    
    // MARK: - Authentication
    func signIn(email: String, password: String) async throws -> User {
        // Mock sign in - replace with actual Firebase/backend auth
        let user = User(name: "Test User", email: email)
        currentUser = user
        return user
    }
    
    func signUp(name: String, email: String, password: String) async throws -> User {
        let user = User(name: name, email: email)
        users.append(user)
        currentUser = user
        return user
    }
    
    func signOut() {
        currentUser = nil
    }
    
    // MARK: - Friends
    func sendFriendRequest(toUserId: String) async throws {
        guard let currentUser = currentUser else { return }
        let request = FriendRequest(
            id: UUID().uuidString,
            fromUserId: currentUser.id,
            toUserId: toUserId,
            status: .pending,
            createdAt: Date()
        )
        friendRequests.append(request)
    }
    
    func acceptFriendRequest(requestId: String) async throws {
        guard let index = friendRequests.firstIndex(where: { $0.id == requestId }),
              friendRequests[index].status == .pending else { return }
        
        friendRequests[index].status = .accepted
        
        let friendship = Friendship(
            id: UUID().uuidString,
            user1Id: friendRequests[index].fromUserId,
            user2Id: friendRequests[index].toUserId,
            createdAt: Date()
        )
        friendships.append(friendship)
    }
    
    func getFriends(userId: String) -> [User] {
        let friendIds = friendships
            .filter { $0.user1Id == userId || $0.user2Id == userId }
            .map { $0.user1Id == userId ? $0.user2Id : $0.user1Id }
        
        return users.filter { friendIds.contains($0.id) }
    }
    
    // MARK: - Walls
    func createWall(name: String, memberIds: [String]) async throws -> Wall {
        guard let currentUser = currentUser else { throw NSError(domain: "Not logged in", code: 401) }
        
        var allMembers = memberIds
        if !allMembers.contains(currentUser.id) {
            allMembers.append(currentUser.id)
        }
        
        let wall = Wall(name: name, createdBy: currentUser.id, memberIds: allMembers)
        walls.append(wall)
        return wall
    }
    
    func getWalls(userId: String) -> [Wall] {
        walls.filter { $0.memberIds.contains(userId) }
    }
    
    func getWallMembers(wall: Wall) -> [User] {
        users.filter { wall.memberIds.contains($0.id) }
    }
    
    // MARK: - Posts
    func createPost(_ post: Post) async throws {
        posts.append(post)
        
        // Update wall activity
        if let wallIndex = walls.firstIndex(where: { $0.id == post.wallId }) {
            walls[wallIndex].lastActivityAt = Date()
        }
        
        // Update daily counter
        let dateString = getDateString(Date())
        if let counterIndex = dailyCounters.firstIndex(where: {
            $0.userId == post.creatorId && $0.wallId == post.wallId && $0.date == dateString
        }) {
            dailyCounters[counterIndex].count += 1
        } else {
            dailyCounters.append(DailyPostCounter(userId: post.creatorId, wallId: post.wallId, date: dateString, count: 1))
        }
        
        // Create notifications for other wall members
        if let wall = walls.first(where: { $0.id == post.wallId }),
           let creator = users.first(where: { $0.id == post.creatorId }) {
            for memberId in wall.memberIds where memberId != post.creatorId {
                let notification = AppNotification(
                    id: UUID().uuidString,
                    userId: memberId,
                    type: .newPost,
                    title: "New post on \(wall.name)",
                    message: "\(creator.name) added something to the wall!",
                    relatedWallId: wall.id,
                    relatedPostId: post.id,
                    relatedUserId: creator.id,
                    isRead: false,
                    createdAt: Date()
                )
                notifications.append(notification)
            }
        }
    }
    
    func updatePostPosition(postId: String, x: CGFloat, y: CGFloat, rotation: Double) async throws {
        guard let index = posts.firstIndex(where: { $0.id == postId }) else { return }
        posts[index].x = x
        posts[index].y = y
        posts[index].rotation = rotation
        posts[index].updatedAt = Date()
    }
    
    func deletePost(postId: String) async throws {
        posts.removeAll { $0.id == postId }
        reactions.removeAll { $0.postId == postId }
    }
    
    func getPosts(wallId: String) -> [Post] {
        posts.filter { $0.wallId == wallId }
            .sorted { $0.zIndex < $1.zIndex }
    }
    
    // MARK: - Daily Counter
    func getRemainingPosts(userId: String, wallId: String) -> Int {
        let dateString = getDateString(Date())
        if let counter = dailyCounters.first(where: {
            $0.userId == userId && $0.wallId == wallId && $0.date == dateString
        }) {
            return max(0, 3 - counter.count)
        }
        return 3
    }
    
    func getDateString(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
    
    // MARK: - Reactions
    func addReaction(postId: String, emoji: String) async throws {
        guard let currentUser = currentUser else { return }
        
        // Remove existing reaction from this user on this post
        reactions.removeAll { $0.postId == postId && $0.userId == currentUser.id }
        
        let reaction = Reaction(
            id: UUID().uuidString,
            postId: postId,
            userId: currentUser.id,
            emoji: emoji,
            createdAt: Date()
        )
        reactions.append(reaction)
    }
    
    func getReactions(postId: String) -> [Reaction] {
        reactions.filter { $0.postId == postId }
    }
    
    // MARK: - Notifications
    func getNotifications(userId: String) -> [AppNotification] {
        notifications.filter { $0.userId == userId }
            .sorted { $0.createdAt > $1.createdAt }
    }
    
    func markNotificationAsRead(notificationId: String) {
        if let index = notifications.firstIndex(where: { $0.id == notificationId }) {
            notifications[index].isRead = true
        }
    }
    
    // MARK: - Chat
    func sendMessage(wallId: String, content: String) async throws {
        guard let currentUser = currentUser else { return }
        let message = ChatMessage(
            id: UUID().uuidString,
            wallId: wallId,
            senderId: currentUser.id,
            content: content,
            createdAt: Date()
        )
        chatMessages.append(message)
    }
    
    func getMessages(wallId: String) -> [ChatMessage] {
        chatMessages.filter { $0.wallId == wallId }
            .sorted { $0.createdAt < $1.createdAt }
    }
    
    // MARK: - Mock Data
    private func loadMockData() {
        let user1 = User(name: "You", email: "you@example.com")
        let user2 = User(name: "Alex", email: "alex@example.com")
        let user3 = User(name: "Sam", email: "sam@example.com")
        
        users = [user1, user2, user3]
        currentUser = user1
        
        // Mock friendships
        friendships = [
            Friendship(id: UUID().uuidString, user1Id: user1.id, user2Id: user2.id, createdAt: Date()),
            Friendship(id: UUID().uuidString, user1Id: user1.id, user2Id: user3.id, createdAt: Date())
        ]
        
        // Mock wall
        let wall1 = Wall(name: "Best Friends", createdBy: user1.id, memberIds: [user1.id, user2.id, user3.id])
        walls = [wall1]
    }
}

// MARK: - Media Service
class MediaService {
    static let shared = MediaService()
    
    func uploadImage(_ image: UIImage) async throws -> String {
        // Mock upload - replace with actual storage (Firebase Storage, S3, etc.)
        return "https://picsum.photos/400/400?random=\(UUID().uuidString)"
    }
    
    func uploadVoiceNote(_ data: Data) async throws -> String {
        // Mock upload
        return "https://example.com/voice/\(UUID().uuidString).m4a"
    }
    
    func uploadDoodle(_ image: UIImage) async throws -> String {
        // Mock upload
        return "https://example.com/doodle/\(UUID().uuidString).png"
    }
}
