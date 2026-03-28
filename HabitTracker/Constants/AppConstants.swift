//
//  AppConstants.swift
//  HabitTracker
//
//  앱 전역 상수 정의
//

import SwiftUI

/// 앱 전역 상수
enum AppConstants {
    /// 무료 사용자 최대 습관 개수
    static let freeHabitLimit: Int = 3

    /// 프리미엄 월간 구독 가격
    static let premiumMonthlyPrice: String = "$1.99"

    /// 프리미엄 상품 ID
    static let premiumProductID: String = "com.entangle.habittracker.premium.monthly"

    /// 앱 이름
    static let appName: String = "HabitTracker"
}

/// 디자인 시스템 컬러
enum AppColor {
    /// 코랄 포인트 컬러
    static let coral = Color(hex: "FF6B6B")

    /// 틸 포인트 컬러
    static let teal = Color(hex: "4ECDC4")

    /// 기본 배경색 (다크)
    static let background = Color(hex: "1A1A2E")

    /// 보조 배경색
    static let secondaryBackground = Color(hex: "16213E")

    /// 카드 배경색
    static let cardBackground = Color(hex: "0F3460")

    /// 텍스트 기본 색상
    static let textPrimary = Color.white

    /// 텍스트 보조 색상
    static let textSecondary = Color.gray

    /// 성공 색상
    static let success = Color(hex: "2ECC71")

    /// 카테고리별 색상
    static func categoryColor(for category: HabitCategory) -> Color {
        switch category {
        case .health:
            return coral
        case .learning:
            return Color(hex: "5B86E5")
        case .productivity:
            return teal
        case .other:
            return Color(hex: "A29BFE")
        }
    }
}
