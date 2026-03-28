//
//  MainTabView.swift
//  HabitTracker
//
//  메인 탭 네비게이션 뷰
//

import SwiftUI

/// 메인 탭 뷰 - 오늘 / 통계 / 설정
struct MainTabView: View {
    /// 현재 선택된 탭
    @State private var selectedTab: Int = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            TodayView()
                .tabItem {
                    Label("오늘", systemImage: "checkmark.circle.fill")
                }
                .tag(0)

            StatisticsView()
                .tabItem {
                    Label("통계", systemImage: "chart.bar.fill")
                }
                .tag(1)

            SettingsView()
                .tabItem {
                    Label("설정", systemImage: "gearshape.fill")
                }
                .tag(2)
        }
        .tint(AppColor.teal)
    }
}

#Preview {
    MainTabView()
        .preferredColorScheme(.dark)
}
