//
//  HabitTrackerApp.swift
//  HabitTracker
//
//  메인 앱 진입점
//

import SwiftUI
import SwiftData

/// 앱 진입점 - 메인 탭 네비게이션 구성
@main
struct HabitTrackerApp: App {
    @StateObject private var notificationService = NotificationService()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(notificationService)
                .preferredColorScheme(.dark)
        }
        .modelContainer(for: [Habit.self, HabitCompletion.self])
    }
}
