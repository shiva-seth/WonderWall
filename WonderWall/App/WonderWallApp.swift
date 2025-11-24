//
//  WonderWallApp.swift
//  WonderWall
//
//  Created by Shiva Seth on 24/11/25.
//

import SwiftUI

@main
struct WonderWallApp: App {
    @StateObject private var backend = BackendService.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(backend)
        }
    }
}
