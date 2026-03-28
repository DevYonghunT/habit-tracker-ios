//
//  TodayViewModel.swift
//  HabitTracker
//
//  오늘 탭 뷰모델 - 습관 체크리스트 관리
//

import Foundation
import SwiftData
import SwiftUI

/// 오늘 탭 뷰모델 - 습관 CRUD 및 완료 체크 관리
@MainActor
@Observable
final class TodayViewModel {
    /// 선택된 날짜 (기본: 오늘)
    var selectedDate: Date = Date()

    /// 습관 추가/편집 시트 표시 여부
    var showingAddSheet: Bool = false

    /// 편집 중인 습관 (nil이면 신규 추가)
    var editingHabit: Habit?

    /// 프리미엄 업그레이드 안내 표시 여부
    var showingPremiumAlert: Bool = false

    /// 에러 메시지
    var errorMessage: String?

    /// 습관 완료/취소 토글
    /// - Parameters:
    ///   - habit: 대상 습관
    ///   - context: SwiftData 모델 컨텍스트
    func toggleCompletion(for habit: Habit, context: ModelContext) {
        let today = selectedDate.startOfDay

        if let existingCompletion = habit.completions.first(where: { $0.date.isSameDay(as: today) }) {
            // 이미 완료된 경우 취소
            context.delete(existingCompletion)
        } else {
            // 완료 기록 추가
            let completion = HabitCompletion(date: today, habit: habit)
            context.insert(completion)
        }

        do {
            try context.save()
        } catch {
            errorMessage = "저장 실패: \(error.localizedDescription)"
        }
    }

    /// 습관 삭제
    /// - Parameters:
    ///   - habit: 삭제할 습관
    ///   - context: SwiftData 모델 컨텍스트
    func deleteHabit(_ habit: Habit, context: ModelContext) {
        context.delete(habit)
        do {
            try context.save()
        } catch {
            errorMessage = "삭제 실패: \(error.localizedDescription)"
        }
    }

    /// 습관 추가 가능 여부 확인
    /// - Parameters:
    ///   - currentCount: 현재 습관 개수
    ///   - isPremium: 프리미엄 여부
    /// - Returns: 추가 가능 여부
    func canAddHabit(currentCount: Int, isPremium: Bool) -> Bool {
        if isPremium { return true }
        return currentCount < AppConstants.freeHabitLimit
    }

    /// 오늘 달성률 계산
    /// - Parameter habits: 습관 목록
    /// - Returns: 0.0 ~ 1.0 달성률
    func completionRate(for habits: [Habit]) -> Double {
        guard !habits.isEmpty else { return 0 }
        let completedCount = habits.filter { $0.isCompleted(on: selectedDate) }.count
        return Double(completedCount) / Double(habits.count)
    }
}
