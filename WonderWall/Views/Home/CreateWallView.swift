//
//  CreateWallView.swift
//  WonderWall
//
//  Created by Shiva Seth on 24/11/25.
//
// MARK: - Create Wall View
struct CreateWallView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var backend: BackendService
    
    @State private var wallName = ""
    @State private var selectedFriends: Set<String> = []
    @State private var isCreating = false
    
    var friends: [User] {
        guard let userId = backend.currentUser?.id else { return [] }
        return backend.getFriends(userId: userId)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "FFF5F7").ignoresSafeArea()
                
                VStack(spacing: 24) {
                    // Wall Name
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Wall Name")
                            .font(.headline)
                        TextField("Enter wall name", text: $wallName)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    }
                    .padding(.horizontal)
                    
                    // Select Friends
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Add Friends")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        if friends.isEmpty {
                            Text("No friends yet. Add friends first!")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .padding()
                        } else {
                            ScrollView {
                                VStack(spacing: 12) {
                                    ForEach(friends) { friend in
                                        FriendSelectRow(
                                            friend: friend,
                                            isSelected: selectedFriends.contains(friend.id)
                                        ) {
                                            if selectedFriends.contains(friend.id) {
                                                selectedFriends.remove(friend.id)
                                            } else {
                                                selectedFriends.insert(friend.id)
                                            }
                                        }
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                    }
                    
                    Spacer()
                    
                    // Create Button
                    Button {
                        createWall()
                    } label: {
                        HStack {
                            if isCreating {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Text("Create Wall")
                                    .fontWeight(.semibold)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(
                                colors: [Color(hex: "FF9A9E"), Color(hex: "FAD0C4")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .foregroundColor(.white)
                        .cornerRadius(15)
                    }
                    .disabled(wallName.isEmpty || selectedFriends.isEmpty || isCreating)
                    .opacity((wallName.isEmpty || selectedFriends.isEmpty) ? 0.5 : 1)
                    .padding(.horizontal)
                    .padding(.bottom)
                }
                .padding(.top)
            }
            .navigationTitle("New Wall")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func createWall() {
        isCreating = true
        Task {
            do {
                _ = try await backend.createWall(name: wallName, memberIds: Array(selectedFriends))
                dismiss()
            } catch {
                print("Error creating wall: \(error)")
            }
            isCreating = false
        }
    }
}

// MARK: - Friend Select Row
struct FriendSelectRow: View {
    let friend: User
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 15) {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "FFB6C1"), Color(hex: "FFC0CB")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 50, height: 50)
                    .overlay(
                        Text(String(friend.name.prefix(1)))
                            .font(.title3.bold())
                            .foregroundColor(.white)
                    )
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(friend.name)
                        .font(.headline)
                        .foregroundColor(.primary)
                    Text(friend.email)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(isSelected ? Color(hex: "FF9A9E") : .secondary)
                    .font(.title2)
            }
            .padding()
            .background(Color.white)
            .cornerRadius(15)
            .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
        }
    }
}
