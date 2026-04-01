//
//  SettingsView.swift
//  HabitTracker
//
//  설정 탭 뷰
//

import SwiftUI

/// 설정 탭 - 알림, 캘린더, 정보
struct SettingsView: View {
    @State private var viewModel = SettingsViewModel()
    @EnvironmentObject private var notificationService: NotificationService

    var body: some View {
        NavigationStack {
            ZStack {
                AppColor.background.ignoresSafeArea()

                List {
                    // 알림 섹션
                    notificationSection

                    // 캘린더 섹션
                    calendarSection

                    // 앱 정보
                    aboutSection
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("설정")
        }
    }

    /// 알림 섹션
    private var notificationSection: some View {
        Section {
            HStack {
                Image(systemName: "bell.fill")
                    .foregroundStyle(AppColor.teal)

                Text("알림 권한")

                Spacer()

                Text(notificationService.isAuthorized ? "허용됨" : "거부됨")
                    .font(.caption)
                    .foregroundStyle(notificationService.isAuthorized ? AppColor.success : AppColor.coral)
            }

            // 알림 권한 거부 시 설정 이동 안내
            if notificationService.isDenied {
                Button {
                    notificationService.openAppNotificationSettings()
                } label: {
                    HStack {
                        Image(systemName: "gear")
                            .foregroundStyle(AppColor.coral)
                        Text("설정에서 알림을 허용해주세요")
                            .font(.caption)
                            .foregroundStyle(AppColor.textSecondary)
                        Spacer()
                        Image(systemName: "arrow.up.forward.app")
                            .font(.caption)
                            .foregroundStyle(AppColor.textSecondary)
                    }
                }
            }
        } header: {
            Text("알림")
        }
    }

    /// 캘린더 섹션
    private var calendarSection: some View {
        Section {
            NavigationLink {
                ZStack {
                    AppColor.background.ignoresSafeArea()
                    CalendarView()
                        .padding()
                }
                .navigationTitle("캘린더")
            } label: {
                HStack {
                    Image(systemName: "calendar")
                        .foregroundStyle(AppColor.teal)
                    Text("월별 달성 현황")
                }
            }
        } header: {
            Text("캘린더")
        }
    }

    /// 앱 정보 섹션
    private var aboutSection: some View {
        Section {
            HStack {
                Text("버전")
                Spacer()
                Text(viewModel.appVersion)
                    .foregroundStyle(AppColor.textSecondary)
            }

            HStack {
                Text("개발")
                Spacer()
                Text("Team Entangle")
                    .foregroundStyle(AppColor.textSecondary)
            }
        } header: {
            Text("정보")
        }
    }
}
