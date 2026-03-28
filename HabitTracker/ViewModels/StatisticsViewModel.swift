//
//  StatisticsViewModel.swift
//  HabitTracker
//
//  통계 탭 뷰모델 - 주간/월간 통계 계산
//

import Foundation
import SwiftUI

/// 통계 기간 유형
enum StatsPeriod: String, CaseIterable, Identifiable {
    case weekly = "주간"
    case monthly = "월간"

    var id: String { rawValue }
}

/// 차트용 데이터 포인트
struct ChartDataPoint: Identifiable {
    let id = UUID()
    let label: String
    let value: Double
    let date: Date
}

/// 통계 탭 뷰모델
@MainActor
@Observable
final class StatisticsViewModel {
    /// 선택된 통계 기간
    var selectedPeriod: StatsPeriod = .weekly

    /// 주간 차트 데이터 생성
    /// - Parameter habits: 습관 목록
    /// - Returns: 7일간의 일별 달성률 데이터
    func weeklyData(for habits: [Habit]) -> [ChartDataPoint] {
        let today = Date().startOfDay
        return (0..<7).reversed().map { daysAgo in
            let date = today.adding(days: -daysAgo)
            let rate = dailyCompletionRate(for: habits, on: date)
            let label = date.formatted(as: "E")
            return ChartDataPoint(label: label, value: rate, date: date)
        }
    }

    /// 월간 차트 데이터 생성
    /// - Parameter habits: 습관 목록
    /// - Returns: 해당 월 일수만큼의 일별 달성률 데이터
    func monthlyData(for habits: [Habit]) -> [ChartDataPoint] {
        let today = Date().startOfDay
        let daysInMonth = Calendar.current.range(of: .day, in: .month, for: today)?.count ?? 30
        return (0..<daysInMonth).reversed().map { daysAgo in
            let date = today.adding(days: -daysAgo)
            let rate = dailyCompletionRate(for: habits, on: date)
            let label = date.formatted(as: "d")
            return ChartDataPoint(label: label, value: rate, date: date)
        }
    }

    /// 특정 날짜의 달성률 계산
    /// - Parameters:
    ///   - habits: 습관 목록
    ///   - date: 대상 날짜
    /// - Returns: 0.0 ~ 1.0 달성률
    func dailyCompletionRate(for habits: [Habit], on date: Date) -> Double {
        guard !habits.isEmpty else { return 0 }
        let completedCount = habits.filter { $0.isCompleted(on: date) }.count
        return Double(completedCount) / Double(habits.count)
    }

    /// 전체 평균 달성률
    /// - Parameters:
    ///   - habits: 습관 목록
    ///   - days: 기간 (일 수)
    /// - Returns: 0.0 ~ 1.0 평균 달성률
    func averageCompletionRate(for habits: [Habit], days: Int) -> Double {
        let today = Date().startOfDay
        let rates = (0..<days).map { daysAgo in
            dailyCompletionRate(for: habits, on: today.adding(days: -daysAgo))
        }
        guard !rates.isEmpty else { return 0 }
        return rates.reduce(0, +) / Double(rates.count)
    }

    /// 최고 스트릭 습관 찾기
    /// - Parameter habits: 습관 목록
    /// - Returns: 최고 스트릭을 가진 습관 (없으면 nil)
    func topStreakHabit(from habits: [Habit]) -> Habit? {
        habits.max(by: { $0.bestStreak < $1.bestStreak })
    }
}
