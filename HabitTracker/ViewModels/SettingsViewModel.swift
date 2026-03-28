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
    /// 프리미엄 서비스 (공유 인스턴스 — 앱 전체에서 단일 PremiumService 사용)
    var premiumService: PremiumService

    init(premiumService: PremiumService = .shared) {
        self.premiumService = premiumService
    }

    /// 프리미엄 구매 시트 표시 여부
    var showingPremiumSheet: Bool = false

    /// 앱 버전 정보
    var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }
}
