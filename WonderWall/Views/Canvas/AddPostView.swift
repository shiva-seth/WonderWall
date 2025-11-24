//
//  AddPostView.swift
//  WonderWall
//
//  Created by Shiva Seth on 24/11/25.
//

import SwiftUI
import PhotosUI

struct AddPostView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var backend: BackendService
    
    let wall: Wall
    
    @State private var selectedType: PostType?
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "FFF5F7").ignoresSafeArea()
                
                VStack(spacing: 20) {
                    Text("What would you like to add?")
                        .font(.title2.bold())
                        .padding(.top, 30)
                    
                    VStack(spacing: 16) {
                        PostTypeButton(
                            icon: "photo.fill",
                            title: "Photo",
                            color: Color(hex: "FF9A9E"),
                            action: { selectedType = .photo }
                        )
                        
                        PostTypeButton(
                            icon: "waveform",
                            title: "Voice Note",
                            color: Color(hex: "A8E6CF"),
                            action: { selectedType = .voiceNote }
                        )
                        
                        PostTypeButton(
                            icon: "text.quote",
                            title: "Text Note",
                            color: Color(hex: "FFD3B6"),
                            action: { selectedType = .textNote }
                        )
                        
                        PostTypeButton(
                            icon: "scribble",
                            title: "Doodle",
                            color: Color(hex: "FFAAA5"),
                            action: { selectedType = .doodle }
                        )
                        
                        PostTypeButton(
                            icon: "sparkles",
                            title: "GIF",
                            color: Color(hex: "D4A5FF"),
                            action: { selectedType = .gif }
                        )
                    }
                    .padding(.horizontal, 30)
                    
                    Spacer()
                }
            }
            .navigationTitle("Add to Wall")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .sheet(item: $selectedType) { type in
                switch type {
                case .photo:
                    PhotoPostCreator(wall: wall)
                case .voiceNote:
                    VoiceNotePostCreator(wall: wall)
                case .textNote:
                    TextNotePostCreator(wall: wall)
                case .doodle:
                    DoodlePostCreator(wall: wall)
                case .gif:
                    GifPostCreator(wall: wall)
                }
            }
        }
    }
}

// MARK: - Post Type Button
struct PostTypeButton: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 20) {
                Image(systemName: icon)
                    .font(.system(size: 30))
                    .foregroundColor(.white)
                    .frame(width: 60, height: 60)
                    .background(color)
                    .clipShape(Circle())
                
                Text(title)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color.white)
            .cornerRadius(15)
            .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
        }
    }
}

// MARK: - Photo Post Creator
struct PhotoPostCreator: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var backend: BackendService
    
    let wall: Wall
    
    @State private var selectedImage: PhotosPickerItem?
    @State private var imageData: Data?
    @State private var selectedFrame: PhotoFrame = .none
    @State private var caption = ""
    @State private var isCreating = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "FFF5F7").ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Photo Picker
                        PhotosPicker(selection: $selectedImage, matching: .images) {
                            if let imageData = imageData, let uiImage = UIImage(data: imageData) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 300, height: 300)
                                    .clipShape(RoundedRectangle(cornerRadius: 15))
                            } else {
                                RoundedRectangle(cornerRadius: 15)
                                    .fill(Color.gray.opacity(0.2))
                                    .frame(width: 300, height: 300)
                                    .overlay(
                                        VStack(spacing: 12) {
                                            Image(systemName: "photo.badge.plus")
                                                .font(.system(size: 50))
                                                .foregroundColor(.secondary)
                                            Text("Select Photo")
                                                .foregroundColor(.secondary)
                                        }
                                    )
                            }
                        }
                        .onChange(of: selectedImage) { newValue in
                            Task {
                                if let data = try? await newValue?.loadTransferable(type: Data.self) {
                                    imageData = data
                                }
                            }
                        }
                        
                        // Frame Selection
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Frame Style")
                                .font(.headline)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(PhotoFrame.allCases, id: \.self) { frame in
                                        FrameOption(
                                            frame: frame,
                                            isSelected: selectedFrame == frame
                                        ) {
                                            selectedFrame = frame
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                        
                        // Caption
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Caption (optional)")
                                .font(.headline)
                            TextField("Add a caption...", text: $caption, axis: .vertical)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .lineLimit(3...6)
                        }
                        .padding(.horizontal)
                        
                        // Create Button
                        Button {
                            createPost()
                        } label: {
                            HStack {
                                if isCreating {
                                    ProgressView()
                                        .tint(.white)
                                } else {
                                    Text("Add to Wall")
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
                        .disabled(imageData == nil || isCreating)
                        .opacity(imageData == nil ? 0.5 : 1)
                        .padding(.horizontal)
                        .padding(.bottom)
                    }
                    .padding(.top)
                }
            }
            .navigationTitle("Photo Post")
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
    
    private func createPost() {
        guard let userId = backend.currentUser?.id else { return }
        isCreating = true
        
        Task {
            var post = Post(
                wallId: wall.id,
                creatorId: userId,
                type: .photo,
                x: CGFloat.random(in: -200...200),
                y: CGFloat.random(in: -200...200),
                rotation: Double.random(in: -5...5)
            )
            
            post.photoFrame = selectedFrame
            post.caption = caption.isEmpty ? nil : caption
            
            // Mock upload - in real app, upload image first
            post.photoURL = "https://picsum.photos/400/400"
            
            try? await backend.createPost(post)
            dismiss()
        }
    }
}

// MARK: - Frame Option
struct FrameOption: View {
    let frame: PhotoFrame
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(frameColor)
                    .frame(width: 60, height: 60)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(isSelected ? Color(hex: "FF9A9E") : Color.clear, lineWidth: 3)
                    )
                
                Text(frame.displayName)
                    .font(.caption2)
                    .foregroundColor(isSelected ? Color(hex: "FF9A9E") : .secondary)
            }
        }
    }
    
    var frameColor: Color {
        switch frame {
        case .none: return Color.gray.opacity(0.2)
        case .polaroid: return Color.white
        case .doodle: return Color(hex: "FFE5E5")
        case .neon: return Color(hex: "E0F7FF")
        case .tape: return Color(hex: "FFF9E5")
        case .pastel: return Color(hex: "F5E5FF")
        case .vintage: return Color(hex: "F5DEB3")
        }
    }
}

// MARK: - Text Note Post Creator
struct TextNotePostCreator: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var backend: BackendService
    
    let wall: Wall
    
    @State private var text = ""
    @State private var selectedColor = "FFD3B6"
    @State private var selectedFont: TextFont = .handwritten
    @State private var isCreating = false
    
    let colors = ["FFD3B6", "FFE5E5", "E5F0FF", "E5FFE5", "FFE5F5", "FFF9E5"]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "FFF5F7").ignoresSafeArea()
                
                VStack(spacing: 24) {
                    // Preview
                    RoundedRectangle(cornerRadius: 15)
                        .fill(Color(hex: selectedColor))
                        .frame(height: 250)
                        .overlay(
                            TextEditor(text: $text)
                                .font(.custom(selectedFont.fontName, size: 20))
                                .scrollContentBackground(.hidden)
                                .background(Color.clear)
                                .padding()
                        )
                        .padding()
                    
                    // Color Selection
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Color")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(colors, id: \.self) { color in
                                    Circle()
                                        .fill(Color(hex: color))
                                        .frame(width: 50, height: 50)
                                        .overlay(
                                            Circle()
                                                .stroke(selectedColor == color ? Color.primary : Color.clear, lineWidth: 3)
                                        )
                                        .onTapGesture {
                                            selectedColor = color
                                        }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    
                    // Font Selection
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Font")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        HStack(spacing: 12) {
                            ForEach(TextFont.allCases, id: \.self) { font in
                                Button {
                                    selectedFont = font
                                } label: {
                                    Text("Aa")
                                        .font(.custom(font.fontName, size: 20))
                                        .foregroundColor(.primary)
                                        .padding()
                                        .background(selectedFont == font ? Color(hex: "FF9A9E").opacity(0.2) : Color.white)
                                        .cornerRadius(10)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    Spacer()
                    
                    // Create Button
                    Button {
                        createPost()
                    } label: {
                        HStack {
                            if isCreating {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Text("Add to Wall")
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
                    .disabled(text.isEmpty || isCreating)
                    .opacity(text.isEmpty ? 0.5 : 1)
                    .padding()
                }
            }
            .navigationTitle("Text Note")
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
    
    private func createPost() {
        guard let userId = backend.currentUser?.id else { return }
        isCreating = true
        
        Task {
            var post = Post(
                wallId: wall.id,
                creatorId: userId,
                type: .textNote,
                x: CGFloat.random(in: -200...200),
                y: CGFloat.random(in: -200...200),
                rotation: Double.random(in: -5...5)
            )
            
            post.textContent = text
            post.textColor = selectedColor
            post.textFont = selectedFont
            
            try? await backend.createPost(post)
            dismiss()
        }
    }
}

// MARK: - Placeholder Creators
struct VoiceNotePostCreator: View {
    let wall: Wall
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            Text("Voice Note Creator - Implementation needed")
                .navigationTitle("Voice Note")
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Cancel") { dismiss() }
                    }
                }
        }
    }
}

struct DoodlePostCreator: View {
    let wall: Wall
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            Text("Doodle Creator - Implementation needed")
                .navigationTitle("Doodle")
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Cancel") { dismiss() }
                    }
                }
        }
    }
}

struct GifPostCreator: View {
    let wall: Wall
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            Text("GIF Picker - Implementation needed")
                .navigationTitle("GIF")
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Cancel") { dismiss() }
                    }
                }
        }
    }
}

extension PostType: Identifiable {
    var id: String { rawValue }
}
