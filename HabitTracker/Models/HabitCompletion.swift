//
//  HabitCompletion.swift
//  HabitTracker
//
//  습관 완료 기록 모델 (SwiftData)
//

import Foundation
import SwiftData

/// 습관 완료 기록 - 날짜별 체크 기록
@Model
final class HabitCompletion {
    /// 고유 식별자
    var id: UUID
    /// 완료 날짜
    var date: Date
    /// 연결된 습관
    var habit: Habit?

    init(date: Date, habit: Habit) {
        self.id = UUID()
        self.date = date.startOfDay
        self.habit = habit
    }
}
