//
//  SettingsViewModel.swift
//  HabitTracker
//
//  설정 탭 뷰모델
//

import Foundation
import SwiftUI

/// 설정 탭 뷰모델
@MainActor
@Observable
final class SettingsViewModel {
    /// 앱 버전 정보
    var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }
}
