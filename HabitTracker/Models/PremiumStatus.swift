//
//  PremiumStatus.swift
//  HabitTracker
//
//  프리미엄 구독 상태 모델
//

import Foundation

/// 프리미엄 구독 상태 관리
struct PremiumStatus {
    /// 프리미엄 활성화 여부
    var isActive: Bool

    /// 구독 만료일
    var expirationDate: Date?

    /// 무료 사용자의 습관 추가 가능 여부
    func canAddHabit(currentCount: Int) -> Bool {
        if isActive { return true }
        return currentCount < AppConstants.freeHabitLimit
    }

    /// 상세 통계 접근 가능 여부
    var canAccessDetailedStats: Bool {
        isActive
    }

    /// 커스텀 카테고리 사용 가능 여부
    var canUseCustomCategories: Bool {
        isActive
    }
}
