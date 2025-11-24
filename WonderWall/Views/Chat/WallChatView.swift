//
//  WallChatView.swift
//  WonderWall
//
//  Created by Shiva Seth on 24/11/25.
//

// MARK: - Wall Chat View
struct WallChatView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var backend: BackendService
    
    let wall: Wall
    
    @State private var messageText = ""
    @State private var scrollProxy: ScrollViewProxy?
    
    var messages: [ChatMessage] {
        backend.getMessages(wallId: wall.id)
    }
    
    var members: [User] {
        backend.getWallMembers(wall: wall)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "FFF5F7").ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Members Bar
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: -8) {
                            ForEach(members) { member in
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [Color(hex: "FFB6C1"), Color(hex: "FFC0CB")],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 35, height: 35)
                                    .overlay(
                                        Text(String(member.name.prefix(1)))
                                            .font(.caption.bold())
                                            .foregroundColor(.white)
                                    )
                                    .overlay(
                                        Circle()
                                            .stroke(Color.white, lineWidth: 2)
                                    )
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.vertical, 12)
                    .background(Color.white)
                    
                    // Messages
                    if messages.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "message")
                                .font(.system(size: 50))
                                .foregroundColor(.secondary.opacity(0.5))
                            
                            Text("No messages yet")
                                .font(.headline)
                                .foregroundColor(.secondary)
                            
                            Text("Start the conversation!")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxHeight: .infinity)
                    } else {
                        ScrollViewReader { proxy in
                            ScrollView {
                                LazyVStack(spacing: 12) {
                                    ForEach(messages) { message in
                                        MessageBubble(message: message)
                                            .id(message.id)
                                    }
                                }
                                .padding()
                            }
                            .onAppear {
                                scrollProxy = proxy
                                scrollToBottom()
                            }
                            .onChange(of: messages.count) { _ in
                                scrollToBottom()
                            }
                        }
                    }
                    
                    // Input Bar
                    HStack(spacing: 12) {
                        TextField("Message", text: $messageText)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                        
                        Button {
                            sendMessage()
                        } label: {
                            Image(systemName: "arrow.up.circle.fill")
                                .font(.system(size: 32))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: messageText.isEmpty ?
                                            [Color.gray, Color.gray.opacity(0.7)] :
                                            [Color(hex: "FF9A9E"), Color(hex: "FAD0C4")],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }
                        .disabled(messageText.isEmpty)
                    }
                    .padding()
                    .background(Color.white)
                }
            }
            .navigationTitle(wall.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func sendMessage() {
        guard !messageText.isEmpty else { return }
        
        Task {
            try? await backend.sendMessage(wallId: wall.id, content: messageText)
            messageText = ""
        }
    }
    
    private func scrollToBottom() {
        if let lastMessage = messages.last {
            withAnimation {
                scrollProxy?.scrollTo(lastMessage.id, anchor: .bottom)
            }
        }
    }
}

// MARK: - Message Bubble
struct MessageBubble: View {
    @EnvironmentObject var backend: BackendService
    let message: ChatMessage
    
    var sender: User? {
        backend.users.first { $0.id == message.senderId }
    }
    
    var isCurrentUser: Bool {
        message.senderId == backend.currentUser?.id
    }
    
    var body: some View {
        HStack {
            if isCurrentUser {
                Spacer()
            }
            
            VStack(alignment: isCurrentUser ? .trailing : .leading, spacing: 4) {
                if !isCurrentUser, let sender = sender {
                    Text(sender.name)
                        .font(.caption.bold())
                        .foregroundColor(.secondary)
                }
                
                Text(message.content)
                    .font(.body)
                    .foregroundColor(isCurrentUser ? .white : .primary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(
                        isCurrentUser ?
                            LinearGradient(
                                colors: [Color(hex: "FF9A9E"), Color(hex: "FAD0C4")],
                                startPoint: .leading,
                                endPoint: .trailing
                            ).opacity(1) :
                            LinearGradient(
                                colors: [Color.white, Color.white],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                    )
                    .cornerRadius(20)
                    .shadow(color: Color.black.opacity(0.05), radius: 3, x: 0, y: 1)
                
                Text(message.createdAt, style: .time)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            if !isCurrentUser {
                Spacer()
            }
        }
    }
}

// MARK: - Daily Reminder System
class NotificationManager: ObservableObject {
    static let shared = NotificationManager()
    
    private init() {}
    
    func scheduleDailyReminders() {
        // This would integrate with UNUserNotificationCenter
        // Schedule notifications for users who haven't posted
    }
    
    func sendPostNotification(wall: Wall, creator: User, to userId: String) {
        let notification = AppNotification(
            id: UUID().uuidString,
            userId: userId,
            type: .newPost,
            title: "New post on \(wall.name)",
            message: "\(creator.name) added something to the wall!",
            relatedWallId: wall.id,
            relatedPostId: nil,
            relatedUserId: creator.id,
            isRead: false,
            createdAt: Date()
        )
        
        BackendService.shared.notifications.append(notification)
    }
    
    func sendDailyReminder(to userId: String, wall: Wall, remaining: Int) {
        let notification = AppNotification(
            id: UUID().uuidString,
            userId: userId,
            type: .dailyReminder,
            title: "Don't forget to post!",
            message: "\(remaining) posts waiting for you on \(wall.name) — drop something today!",
            relatedWallId: wall.id,
            relatedPostId: nil,
            relatedUserId: nil,
            isRead: false,
            createdAt: Date()
        )
        
        BackendService.shared.notifications.append(notification)
    }
}

// MARK: - Post Animation Helper
struct PostDropAnimation: ViewModifier {
    @State private var offset: CGFloat = -300
    @State private var opacity: Double = 0
    
    func body(content: Content) -> some View {
        content
            .offset(y: offset)
            .opacity(opacity)
            .onAppear {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                    offset = 0
                    opacity = 1
                }
            }
    }
}

extension View {
    func postDropAnimation() -> some View {
        modifier(PostDropAnimation())
    }
}

// MARK: - Haptic Feedback Helper
class HapticManager {
    static let shared = HapticManager()
    
    private init() {}
    
    func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }
    
    func notification(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(type)
    }
    
    func selection() {
        let generator = UISelectionFeedbackGenerator()
        generator.selectionChanged()
    }
}

// MARK: - Real-time Updates Helper
// In a real app, this would connect to Firebase Realtime Database or WebSockets
class RealtimeManager: ObservableObject {
    static let shared = RealtimeManager()
    
    private init() {}
    
    func startListening(wallId: String) {
        // Set up real-time listeners for:
        // - New posts
        // - Post position updates
        // - New messages
        // - Reactions
    }
    
    func stopListening(wallId: String) {
        // Clean up listeners
    }
    
    func broadcastPostUpdate(_ post: Post) {
        // Send update to all connected clients
    }
}
