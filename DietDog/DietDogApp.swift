//
//  DietDogApp.swift
//  DietDog
//
//  Created by Sep on 15.12.2025.
//

import SwiftUI

@main
struct DietDogApp: App {
    @StateObject private var authManager = ConvexAuthenticationManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authManager)
        }
    }
}
