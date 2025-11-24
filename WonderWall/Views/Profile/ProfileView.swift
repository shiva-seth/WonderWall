//
//  ProfileView.swift
//  WonderWall
//
//  Created by Shiva Seth on 24/11/25.
//

// MARK: - Profile View
struct ProfileView: View {
    @EnvironmentObject var backend: BackendService
    @State private var showEditProfile = false
    
    var user: User? {
        backend.currentUser
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "FFF5F7").ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Avatar
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Color(hex: "FFB6C1"), Color(hex: "FFC0CB")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 100, height: 100)
                            .overlay(
                                Text(String(user?.name.prefix(1) ?? "?"))
                                    .font(.system(size: 40, weight: .bold))
                                    .foregroundColor(.white)
                            )
                            .padding(.top, 30)
                        
                        VStack(spacing: 8) {
                            Text(user?.name ?? "")
                                .font(.title2.bold())
                            Text(user?.email ?? "")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        
                        if let bio = user?.bio, !bio.isEmpty {
                            Text(bio)
                                .font(.body)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        }
                        
                        // Settings Buttons
                        VStack(spacing: 16) {
                            ProfileButton(icon: "person.circle", title: "Edit Profile") {
                                showEditProfile = true
                            }
                            
                            ProfileButton(icon: "bell", title: "Notifications") {
                                // Open notifications settings
                            }
                            
                            ProfileButton(icon: "lock", title: "Privacy") {
                                // Open privacy settings
                            }
                            
                            ProfileButton(icon: "arrow.right.square", title: "Sign Out", color: .red) {
                                backend.signOut()
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top, 20)
                    }
                    .padding(.bottom, 30)
                }
            }
            .navigationTitle("Profile")
            .sheet(isPresented: $showEditProfile) {
                EditProfileView()
            }
        }
    }
}

// MARK: - Profile Button
struct ProfileButton: View {
    let icon: String
    let title: String
    var color: Color = .primary
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 15) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(color)
                    .frame(width: 30)
                
                Text(title)
                    .font(.body)
                    .foregroundColor(color)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color.white)
            .cornerRadius(15)
            .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
        }
    }
}

// MARK: - Edit Profile View
struct EditProfileView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var backend: BackendService
    
    @State private var name = ""
    @State private var bio = ""
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "FFF5F7").ignoresSafeArea()
                
                VStack(spacing: 20) {
                    TextField("Name", text: $name)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    
                    TextField("Bio", text: $bio, axis: .vertical)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .lineLimit(3...6)
                    
                    Spacer()
                }
                .padding()
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        // Save profile changes
                        dismiss()
                    }
                }
            }
            .onAppear {
                name = backend.currentUser?.name ?? ""
                bio = backend.currentUser?.bio ?? ""
            }
        }
    }
}
