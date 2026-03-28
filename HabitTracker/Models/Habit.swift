//
//  Habit.swift
//  HabitTracker
//
//  습관 데이터 모델 (SwiftData)
//

import Foundation
import SwiftData

/// 습관 카테고리
enum HabitCategory: String, Codable, CaseIterable, Identifiable {
    case health = "건강"
    case learning = "학습"
    case productivity = "생산성"
    case other = "기타"

    var id: String { rawValue }

    /// SF Symbol 아이콘 이름
    var iconName: String {
        switch self {
        case .health: return "heart.fill"
        case .learning: return "book.fill"
        case .productivity: return "bolt.fill"
        case .other: return "star.fill"
        }
    }
}

/// 습관 모델 - SwiftData 영속 객체
@Model
final class Habit {
    /// 고유 식별자
    var id: UUID
    /// 습관 이름
    var name: String
    /// 카테고리 (rawValue로 저장)
    var categoryRawValue: String
    /// 리마인더 활성화 여부
    var reminderEnabled: Bool
    /// 리마인더 시간 (HH:mm 형식)
    var reminderTime: Date?
    /// 생성 일시
    var createdAt: Date
    /// 정렬 순서
    var sortOrder: Int

    /// 완료 기록 (역관계)
    @Relationship(deleteRule: .cascade, inverse: \HabitCompletion.habit)
    var completions: [HabitCompletion]

    /// 카테고리 연산 프로퍼티
    var category: HabitCategory {
        get { HabitCategory(rawValue: categoryRawValue) ?? .other }
        set { categoryRawValue = newValue.rawValue }
    }

    init(
        name: String,
        category: HabitCategory = .other,
        reminderEnabled: Bool = false,
        reminderTime: Date? = nil,
        sortOrder: Int = 0
    ) {
        self.id = UUID()
        self.name = name
        self.categoryRawValue = category.rawValue
        self.reminderEnabled = reminderEnabled
        self.reminderTime = reminderTime
        self.createdAt = Date()
        self.sortOrder = sortOrder
        self.completions = []
    }

    /// 특정 날짜에 완료했는지 확인
    func isCompleted(on date: Date) -> Bool {
        completions.contains { $0.date.isSameDay(as: date) }
    }

    /// 현재 연속 스트릭 계산
    var currentStreak: Int {
        let sortedDates = completions
            .map { $0.date.startOfDay }
            .sorted(by: >)

        guard !sortedDates.isEmpty else { return 0 }

        var streak = 0
        var checkDate = Date().startOfDay

        // 오늘 완료하지 않았으면 어제부터 체크
        if !sortedDates.contains(where: { $0.isSameDay(as: checkDate) }) {
            checkDate = checkDate.adding(days: -1)
        }

        for date in sortedDates {
            if date.isSameDay(as: checkDate) {
                streak += 1
                checkDate = checkDate.adding(days: -1)
            } else if date < checkDate {
                break
            }
        }

        return streak
    }

    /// 최고 연속 스트릭 계산
    var bestStreak: Int {
        let sortedDates = completions
            .map { $0.date.startOfDay }
            .sorted()

        guard !sortedDates.isEmpty else { return 0 }

        var best = 1
        var current = 1

        for i in 1..<sortedDates.count {
            let diff = Calendar.current.dateComponents([.day], from: sortedDates[i - 1], to: sortedDates[i]).day ?? 0
            if diff == 1 {
                current += 1
                best = max(best, current)
            } else if diff > 1 {
                current = 1
            }
            // diff == 0 은 같은 날 중복이므로 무시
        }

        return best
    }
}
