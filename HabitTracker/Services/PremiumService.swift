//
//  PremiumService.swift
//  HabitTracker
//
//  프리미엄 기능 — 모든 기능 무료 해제
//

import Foundation

/// 프리미엄 서비스 — 모든 기능이 무료로 해제됨
@MainActor
final class PremiumService: ObservableObject {
    /// 공유 싱글톤 인스턴스
    static let shared = PremiumService()

    /// 프리미엄 상태 (항상 활성)
    @Published var premiumStatus: PremiumStatus = PremiumStatus(isActive: true)

    init() {}
}
