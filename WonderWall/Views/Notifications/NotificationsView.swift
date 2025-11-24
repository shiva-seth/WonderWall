//
//  NotificationsView.swift
//  WonderWall
//
//  Created by Shiva Seth on 24/11/25.
//

import SwiftUI

struct NotificationsView: View {
    @EnvironmentObject var backend: BackendService
    
    var notifications: [AppNotification] {
        guard let userId = backend.currentUser?.id else { return [] }
        return backend.getNotifications(userId: userId)
    }
    
    var unreadCount: Int {
        notifications.filter { !$0.isRead }.count
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "FFF5F7").ignoresSafeArea()
                
                if notifications.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "bell.slash")
                            .font(.system(size: 60))
                            .foregroundColor(.secondary.opacity(0.5))
                        
                        Text("No notifications")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        
                        Text("We'll let you know when there's\nsomething new!")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(notifications) { notification in
                                NotificationRow(notification: notification)
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Notifications")
            .toolbar {
                if unreadCount > 0 {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Mark All Read") {
                            notifications.forEach { notification in
                                backend.markNotificationAsRead(notificationId: notification.id)
                            }
                        }
                        .font(.subheadline)
                        .foregroundColor(Color(hex: "FF9A9E"))
                    }
                }
            }
        }
    }
}

// MARK: - Notification Row
struct NotificationRow: View {
    @EnvironmentObject var backend: BackendService
    let notification: AppNotification
    
    var iconName: String {
        switch notification.type {
        case .newPost: return "photo.on.rectangle.angled"
        case .reaction: return "heart.fill"
        case .friendRequest: return "person.badge.plus"
        case .dailyReminder: return "clock.badge.exclamationmark"
        case .wallInvite: return "rectangle.3.group"
        }
    }
    
    var iconColor: Color {
        switch notification.type {
        case .newPost: return Color(hex: "FF9A9E")
        case .reaction: return Color(hex: "FFB6C1")
        case .friendRequest: return Color(hex: "A8E6CF")
        case .dailyReminder: return Color(hex: "FFD3B6")
        case .wallInvite: return Color(hex: "D4A5FF")
        }
    }
    
    var body: some View {
        HStack(spacing: 15) {
            // Icon
            Circle()
                .fill(iconColor.opacity(0.2))
                .frame(width: 50, height: 50)
                .overlay(
                    Image(systemName: iconName)
                        .foregroundColor(iconColor)
                        .font(.title3)
                )
            
            // Content
            VStack(alignment: .leading, spacing: 4) {
                Text(notification.title)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text(notification.message)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                
                Text(notification.createdAt, style: .relative)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Unread indicator
            if !notification.isRead {
                Circle()
                    .fill(Color(hex: "FF9A9E"))
                    .frame(width: 10, height: 10)
            }
        }
        .padding()
        .background(notification.isRead ? Color.white : Color(hex: "FF9A9E").opacity(0.05))
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
        .onTapGesture {
            if !notification.isRead {
                backend.markNotificationAsRead(notificationId: notification.id)
            }
            // Navigate to related content if applicable
        }
    }
}
