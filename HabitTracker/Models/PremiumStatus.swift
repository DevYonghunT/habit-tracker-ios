//
//  PremiumStatus.swift
//  HabitTracker
//
//  프리미엄 상태 모델 — 모든 기능 무료 해제
//

import Foundation

/// 프리미엄 상태 — 모든 기능이 항상 활성화됨
struct PremiumStatus {
    /// 프리미엄 활성화 여부 (항상 true)
    var isActive: Bool = true

    /// 습관 추가 가능 여부 — 항상 허용
    func canAddHabit(currentCount: Int) -> Bool {
        return true
    }

    /// 상세 통계 접근 가능 여부 — 항상 허용
    var canAccessDetailedStats: Bool {
        true
    }

    /// 커스텀 카테고리 사용 가능 여부 — 항상 허용
    var canUseCustomCategories: Bool {
        true
    }
}
