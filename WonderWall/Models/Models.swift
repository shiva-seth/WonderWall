//
//  Models.swift
//  WonderWall
//
//  Created by Shiva Seth on 24/11/25.
//
import Foundation
import SwiftUI

// MARK: - User & Authentication
struct User: Identifiable, Codable, Hashable {
    let id: String
    var name: String
    var email: String
    var avatarURL: String?
    var bio: String
    var createdAt: Date
    
    init(id: String = UUID().uuidString, name: String, email: String, avatarURL: String? = nil, bio: String = "", createdAt: Date = Date()) {
        self.id = id
        self.name = name
        self.email = email
        self.avatarURL = avatarURL
        self.bio = bio
        self.createdAt = createdAt
    }
}

// MARK: - Friend Relationships
struct FriendRequest: Identifiable, Codable {
    let id: String
    let fromUserId: String
    let toUserId: String
    var status: RequestStatus
    let createdAt: Date
    
    enum RequestStatus: String, Codable {
        case pending, accepted, declined
    }
}

struct Friendship: Identifiable, Codable {
    let id: String
    let user1Id: String
    let user2Id: String
    let createdAt: Date
}

// MARK: - Wall
struct Wall: Identifiable, Codable, Hashable {
    let id: String
    var name: String
    let createdBy: String
    var memberIds: [String]
    let createdAt: Date
    var lastActivityAt: Date
    
    init(id: String = UUID().uuidString, name: String, createdBy: String, memberIds: [String], createdAt: Date = Date(), lastActivityAt: Date = Date()) {
        self.id = id
        self.name = name
        self.createdBy = createdBy
        self.memberIds = memberIds
        self.createdAt = createdAt
        self.lastActivityAt = lastActivityAt
    }
}

// MARK: - Post Types
enum PostType: String, Codable {
    case photo, voiceNote, textNote, doodle, gif
}

struct Post: Identifiable, Codable, Hashable {
    let id: String
    let wallId: String
    let creatorId: String
    let type: PostType
    var x: CGFloat
    var y: CGFloat
    var rotation: Double
    var zIndex: Int
    let createdAt: Date
    var updatedAt: Date
    
    // Content based on type
    var photoURL: String?
    var photoFrame: PhotoFrame?
    var caption: String?
    var stickers: [StickerData]?
    
    var voiceNoteURL: String?
    var voiceNoteDuration: Double?
    
    var textContent: String?
    var textColor: String?
    var textFont: TextFont?
    
    var doodleURL: String?
    
    var gifURL: String?
    
    init(id: String = UUID().uuidString, wallId: String, creatorId: String, type: PostType, x: CGFloat, y: CGFloat, rotation: Double = 0, zIndex: Int = 0) {
        self.id = id
        self.wallId = wallId
        self.creatorId = creatorId
        self.type = type
        self.x = x
        self.y = y
        self.rotation = rotation
        self.zIndex = zIndex
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

struct StickerData: Codable, Hashable, Identifiable {
    let id: String
    let emoji: String
    var x: CGFloat
    var y: CGFloat
    var scale: CGFloat
    var rotation: Double
}

enum PhotoFrame: String, Codable, CaseIterable {
    case none, polaroid, doodle, neon, tape, pastel, vintage
    
    var displayName: String {
        switch self {
        case .none: return "None"
        case .polaroid: return "Polaroid"
        case .doodle: return "Doodle"
        case .neon: return "Neon"
        case .tape: return "Tape"
        case .pastel: return "Pastel"
        case .vintage: return "Vintage"
        }
    }
}

enum TextFont: String, Codable, CaseIterable {
    case handwritten, clean, bold
    
    var fontName: String {
        switch self {
        case .handwritten: return "Chalkduster"
        case .clean: return "Avenir"
        case .bold: return "AvenirNext-Bold"
        }
    }
}

// MARK: - Reactions
struct Reaction: Identifiable, Codable {
    let id: String
    let postId: String
    let userId: String
    let emoji: String
    let createdAt: Date
}

// MARK: - Daily Post Counter
struct DailyPostCounter: Codable {
    let userId: String
    let wallId: String
    let date: String // YYYY-MM-DD format
    var count: Int
}

// MARK: - Notifications
struct AppNotification: Identifiable, Codable {
    let id: String
    let userId: String
    let type: NotificationType
    let title: String
    let message: String
    let relatedWallId: String?
    let relatedPostId: String?
    let relatedUserId: String?
    var isRead: Bool
    let createdAt: Date
    
    enum NotificationType: String, Codable {
        case newPost, reaction, friendRequest, dailyReminder, wallInvite
    }
}

// MARK: - Monthly Recap
struct MonthlyRecap: Identifiable, Codable {
    let id: String
    let wallId: String
    let month: String // YYYY-MM format
    let postIds: [String]
    let collageURL: String?
    let createdAt: Date
}

// MARK: - Chat Message (Optional)
struct ChatMessage: Identifiable, Codable {
    let id: String
    let wallId: String
    let senderId: String
    let content: String
    let createdAt: Date
}
