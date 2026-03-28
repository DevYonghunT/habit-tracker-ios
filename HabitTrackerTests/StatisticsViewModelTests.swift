// StatisticsViewModelTests.swift
// StatisticsViewModel 테스트 — 달성률, 차트 데이터, 스트릭 탐색

import XCTest
import SwiftData
@testable import HabitTracker

@MainActor
final class StatisticsViewModelTests: XCTestCase {

    private var sut: StatisticsViewModel!
    private var container: ModelContainer!

    override func setUp() {
        super.setUp()
        sut = StatisticsViewModel()
        let schema = Schema([Habit.self, HabitCompletion.self])
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        container = try! ModelContainer(for: schema, configurations: [config])
    }

    override func tearDown() {
        sut = nil
        container = nil
        super.tearDown()
    }

    private func makeHabit(name: String, completedDaysAgo: [Int] = []) -> Habit {
        let habit = Habit(name: name)
        for daysAgo in completedDaysAgo {
            let date = Date().startOfDay.adding(days: -daysAgo)
            let completion = HabitCompletion(date: date, habit: habit)
            habit.completions.append(completion)
        }
        return habit
    }

    // MARK: - νₑ 정상 경로 (Happy Path)

    func test_dailyCompletionRate_allCompleted_returnsOne() {
        let habits = [
            makeHabit(name: "A", completedDaysAgo: [0]),
            makeHabit(name: "B", completedDaysAgo: [0])
        ]

        let rate = sut.dailyCompletionRate(for: habits, on: Date())
        XCTAssertEqual(rate, 1.0, accuracy: 0.01)
    }

    func test_dailyCompletionRate_halfCompleted_returnsHalf() {
        let habits = [
            makeHabit(name: "A", completedDaysAgo: [0]),
            makeHabit(name: "B") // 미완료
        ]

        let rate = sut.dailyCompletionRate(for: habits, on: Date())
        XCTAssertEqual(rate, 0.5, accuracy: 0.01)
    }

    func test_dailyCompletionRate_noneCompleted_returnsZero() {
        let habits = [
            makeHabit(name: "A"),
            makeHabit(name: "B")
        ]

        let rate = sut.dailyCompletionRate(for: habits, on: Date())
        XCTAssertEqual(rate, 0.0, accuracy: 0.01)
    }

    func test_weeklyData_returns7Points() {
        let habits = [makeHabit(name: "A", completedDaysAgo: [0, 1, 2])]

        let data = sut.weeklyData(for: habits)

        XCTAssertEqual(data.count, 7)
    }

    func test_weeklyData_labelsNotEmpty() {
        let habits = [makeHabit(name: "A")]

        let data = sut.weeklyData(for: habits)

        for point in data {
            XCTAssertFalse(point.label.isEmpty)
        }
    }

    func test_monthlyData_returnsCurrentMonthDays() {
        let habits = [makeHabit(name: "A")]
        let expectedDays = Calendar.current.range(of: .day, in: .month, for: Date())?.count ?? 30

        let data = sut.monthlyData(for: habits)

        XCTAssertEqual(data.count, expectedDays)
    }

    func test_averageCompletionRate_fullWeek_calculatesCorrectly() {
        // 7일 중 7일 모두 완료
        let habit = makeHabit(name: "매일", completedDaysAgo: [0, 1, 2, 3, 4, 5, 6])
        let habits = [habit]

        let average = sut.averageCompletionRate(for: habits, days: 7)
        XCTAssertEqual(average, 1.0, accuracy: 0.01)
    }

    func test_averageCompletionRate_partialWeek_calculatesCorrectly() {
        // 7일 중 3일 완료 (1개 습관)
        let habit = makeHabit(name: "부분", completedDaysAgo: [0, 2, 4])
        let habits = [habit]

        let average = sut.averageCompletionRate(for: habits, days: 7)
        XCTAssertEqual(average, 3.0 / 7.0, accuracy: 0.01)
    }

    func test_topStreakHabit_returnsHabitWithHighestBestStreak() {
        let habitA = makeHabit(name: "A", completedDaysAgo: [0, 1]) // bestStreak: 2
        let habitB = makeHabit(name: "B", completedDaysAgo: [0, 1, 2, 3, 4]) // bestStreak: 5
        let habitC = makeHabit(name: "C", completedDaysAgo: [0, 1, 2]) // bestStreak: 3

        let top = sut.topStreakHabit(from: [habitA, habitB, habitC])

        XCTAssertEqual(top?.name, "B")
    }

    func test_selectedPeriod_defaultIsWeekly() {
        XCTAssertEqual(sut.selectedPeriod, .weekly)
    }

    // MARK: - νμ 예외 경로 (Error Path)

    func test_dailyCompletionRate_emptyHabits_returnsZero() {
        let rate = sut.dailyCompletionRate(for: [], on: Date())
        XCTAssertEqual(rate, 0.0)
    }

    func test_averageCompletionRate_emptyHabits_returnsZero() {
        let average = sut.averageCompletionRate(for: [], days: 7)
        XCTAssertEqual(average, 0.0)
    }

    func test_topStreakHabit_emptyList_returnsNil() {
        let top = sut.topStreakHabit(from: [])
        XCTAssertNil(top)
    }

    func test_topStreakHabit_allZeroStreak_returnsOne() {
        let habits = [makeHabit(name: "A"), makeHabit(name: "B")]
        let top = sut.topStreakHabit(from: habits)
        XCTAssertNotNil(top) // max(by:) returns element even with 0
    }

    // MARK: - ντ 경계 경로 (Edge Case)

    func test_weeklyData_noCompletions_allZeroValues() {
        let habits = [makeHabit(name: "빈")]

        let data = sut.weeklyData(for: habits)

        for point in data {
            XCTAssertEqual(point.value, 0.0, accuracy: 0.01)
        }
    }

    func test_dailyCompletionRate_manyHabits_performsWell() {
        let habits = (0..<100).map { makeHabit(name: "H\($0)", completedDaysAgo: [0]) }

        let start = CFAbsoluteTimeGetCurrent()
        let rate = sut.dailyCompletionRate(for: habits, on: Date())
        let elapsed = CFAbsoluteTimeGetCurrent() - start

        XCTAssertEqual(rate, 1.0, accuracy: 0.01)
        XCTAssertLessThan(elapsed, 1.0)
    }

    func test_averageCompletionRate_singleDay_equalsDaily() {
        let habits = [makeHabit(name: "A", completedDaysAgo: [0])]

        let daily = sut.dailyCompletionRate(for: habits, on: Date())
        let average = sut.averageCompletionRate(for: habits, days: 1)

        XCTAssertEqual(daily, average, accuracy: 0.01)
    }
}
