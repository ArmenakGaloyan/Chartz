//
//  ChartzApp.swift
//  Chartz
//
//  Created by Armenak Galoyan on 04.02.26. 

import SwiftUI
import ComposableArchitecture

@main
struct ChartzApp: App {
    var body: some Scene {
        WindowGroup {
            MainTabView(
                store: Store(initialState: AppFeature.State()) {
                    AppFeature()
                }
            )
        }
    }
}
