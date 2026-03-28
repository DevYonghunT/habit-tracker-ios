//
//  NotificationService.swift
//  HabitTracker
//
//  푸시 알림 서비스 - 습관 리마인더 관리
//

import Foundation
import UIKit
import UserNotifications
import os

/// 알림 서비스 - 습관 리마인더 스케줄링 및 권한 관리
@MainActor
final class NotificationService: ObservableObject {
    /// 알림 권한 상태
    @Published var isAuthorized: Bool = false

    /// 알림 권한이 명시적으로 거부됨
    @Published var isDenied: Bool = false

    init() {
        checkAuthorizationStatus()
    }

    /// 알림 권한 상태 확인
    func checkAuthorizationStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { [weak self] settings in
            DispatchQueue.main.async {
                self?.isAuthorized = settings.authorizationStatus == .authorized
                self?.isDenied = settings.authorizationStatus == .denied
            }
        }
    }

    /// 설정 앱의 알림 설정 화면으로 이동 안내
    /// 권한이 거부된 경우 시스템 설정으로 유도
    func openAppNotificationSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        if UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        }
    }

    /// 알림 권한 요청
    func requestAuthorization() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .badge, .sound])
            await MainActor.run {
                self.isAuthorized = granted
            }
            return granted
        } catch {
            Logger(subsystem: "com.entangle.habittracker", category: "Notification").error("알림 권한 요청 실패: \(error.localizedDescription)")
            return false
        }
    }

    /// 습관 리마인더 스케줄링
    /// - Parameters:
    ///   - habit: 대상 습관
    ///   - time: 알림 시간
    func scheduleReminder(for habitID: UUID, name: String, at time: Date) {
        let content = UNMutableNotificationContent()
        content.title = "습관 리마인더"
        content.body = "\(name) 할 시간입니다!"
        content.sound = .default

        let calendar = Calendar.current
        let components = calendar.dateComponents([.hour, .minute], from: time)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)

        let request = UNNotificationRequest(
            identifier: habitID.uuidString,
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error {
                Logger(subsystem: "com.entangle.habittracker", category: "Notification").error("리마인더 스케줄링 실패: \(error.localizedDescription)")
            }
        }
    }

    /// 습관 리마인더 제거
    /// - Parameter habitID: 제거할 습관 ID
    func removeReminder(for habitID: UUID) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [habitID.uuidString])
    }

    /// 모든 리마인더 제거
    func removeAllReminders() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}
