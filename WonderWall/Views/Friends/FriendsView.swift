//
//  FriendsView.swift
//  WonderWall
//
//  Created by Shiva Seth on 24/11/25.
//

// MARK: - Friends View
struct FriendsView: View {
    @EnvironmentObject var backend: BackendService
    @State private var searchText = ""
    @State private var showAddFriend = false
    
    var friends: [User] {
        guard let userId = backend.currentUser?.id else { return [] }
        return backend.getFriends(userId: userId)
    }
    
    var filteredFriends: [User] {
        if searchText.isEmpty {
            return friends
        }
        return friends.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "FFF5F7").ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Search Bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.secondary)
                        TextField("Search friends", text: $searchText)
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(15)
                    .padding()
                    
                    if filteredFriends.isEmpty {
                        VStack(spacing: 20) {
                            Image(systemName: "person.2.slash")
                                .font(.system(size: 60))
                                .foregroundColor(.secondary.opacity(0.5))
                            
                            Text(searchText.isEmpty ? "No friends yet" : "No results")
                                .font(.headline)
                                .foregroundColor(.secondary)
                            
                            if searchText.isEmpty {
                                Button {
                                    showAddFriend = true
                                } label: {
                                    Text("Add Friends")
                                        .fontWeight(.semibold)
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 30)
                                        .padding(.vertical, 12)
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
                        }
                        .frame(maxHeight: .infinity)
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(filteredFriends) { friend in
                                    FriendRow(friend: friend)
                                }
                            }
                            .padding()
                        }
                    }
                }
            }
            .navigationTitle("Friends")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showAddFriend = true
                    } label: {
                        Image(systemName: "person.badge.plus")
                            .foregroundColor(Color(hex: "FF9A9E"))
                    }
                }
            }
            .sheet(isPresented: $showAddFriend) {
                AddFriendView()
            }
        }
    }
}

// MARK: - Friend Row
struct FriendRow: View {
    let friend: User
    
    var body: some View {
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
                Text(friend.email)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding()
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

// MARK: - Add Friend View
struct AddFriendView: View {
    @Environment(\.dismiss) var dismiss
    @State private var email = ""
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "FFF5F7").ignoresSafeArea()
                
                VStack(spacing: 20) {
                    Text("Add friends by email")
                        .font(.headline)
                        .padding(.top, 30)
                    
                    TextField("Email address", text: $email)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                        .padding(.horizontal)
                    
                    Button {
                        // Add friend logic
                        dismiss()
                    } label: {
                        Text("Send Friend Request")
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(
                                    colors: [Color(hex: "FF9A9E"), Color(hex: "FAD0C4")],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(15)
                    }
                    .disabled(email.isEmpty)
                    .opacity(email.isEmpty ? 0.5 : 1)
                    .padding(.horizontal)
                    
                    Spacer()
                }
            }
            .navigationTitle("Add Friend")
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
}
