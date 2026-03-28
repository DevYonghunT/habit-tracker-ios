// HabitModelTests.swift
// Habit, HabitCompletion, HabitCategory 모델 테스트 — 스트릭 계산, 완료 확인

import XCTest
import SwiftData
@testable import HabitTracker

final class HabitModelTests: XCTestCase {

    private var container: ModelContainer!
    private var context: ModelContext!

    @MainActor
    override func setUp() {
        super.setUp()
        let schema = Schema([Habit.self, HabitCompletion.self])
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        container = try! ModelContainer(for: schema, configurations: [config])
        context = container.mainContext
    }

    override func tearDown() {
        container = nil
        context = nil
        super.tearDown()
    }

    private func addCompletion(to habit: Habit, daysAgo: Int) {
        let date = Date().startOfDay.adding(days: -daysAgo)
        let completion = HabitCompletion(date: date, habit: habit)
        habit.completions.append(completion)
    }

    // MARK: - νₑ 정상 경로 (Happy Path) — HabitCategory

    func test_habitCategory_allCases_hasFourCases() {
        XCTAssertEqual(HabitCategory.allCases.count, 4)
    }

    func test_habitCategory_rawValues_korean() {
        XCTAssertEqual(HabitCategory.health.rawValue, "건강")
        XCTAssertEqual(HabitCategory.learning.rawValue, "학습")
        XCTAssertEqual(HabitCategory.productivity.rawValue, "생산성")
        XCTAssertEqual(HabitCategory.other.rawValue, "기타")
    }

    func test_habitCategory_iconNames_notEmpty() {
        for category in HabitCategory.allCases {
            XCTAssertFalse(category.iconName.isEmpty, "\(category) 아이콘 비어있음")
        }
    }

    func test_habitCategory_identifiable_idEqualsRawValue() {
        for category in HabitCategory.allCases {
            XCTAssertEqual(category.id, category.rawValue)
        }
    }

    // MARK: - νₑ 정상 경로 — Habit Init

    @MainActor
    func test_habitInit_defaultValues_createsValidHabit() {
        let habit = Habit(name: "운동")

        XCTAssertEqual(habit.name, "운동")
        XCTAssertEqual(habit.category, .other)
        XCTAssertFalse(habit.reminderEnabled)
        XCTAssertNil(habit.reminderTime)
        XCTAssertEqual(habit.sortOrder, 0)
        XCTAssertTrue(habit.completions.isEmpty)
    }

    @MainActor
    func test_habitInit_withCategory_setsCorrectly() {
        let habit = Habit(name: "독서", category: .learning)

        XCTAssertEqual(habit.category, .learning)
        XCTAssertEqual(habit.categoryRawValue, "학습")
    }

    @MainActor
    func test_habitCategoryProperty_setAndGet_works() {
        let habit = Habit(name: "명상", category: .health)
        XCTAssertEqual(habit.category, .health)

        habit.category = .productivity
        XCTAssertEqual(habit.category, .productivity)
        XCTAssertEqual(habit.categoryRawValue, "생산성")
    }

    // MARK: - νₑ 정상 경로 — isCompleted

    @MainActor
    func test_isCompleted_todayCompleted_returnsTrue() {
        let habit = Habit(name: "테스트")
        let completion = HabitCompletion(date: Date(), habit: habit)
        habit.completions.append(completion)

        XCTAssertTrue(habit.isCompleted(on: Date()))
    }

    @MainActor
    func test_isCompleted_notCompleted_returnsFalse() {
        let habit = Habit(name: "테스트")

        XCTAssertFalse(habit.isCompleted(on: Date()))
    }

    @MainActor
    func test_isCompleted_differentDay_returnsFalse() {
        let habit = Habit(name: "테스트")
        let yesterday = Date().adding(days: -1)
        habit.completions.append(HabitCompletion(date: yesterday, habit: habit))

        XCTAssertFalse(habit.isCompleted(on: Date()))
        XCTAssertTrue(habit.isCompleted(on: yesterday))
    }

    // MARK: - νₑ 정상 경로 — currentStreak

    @MainActor
    func test_currentStreak_consecutiveDaysIncludingToday_countsCorrectly() {
        let habit = Habit(name: "연속")
        // 오늘, 어제, 그제 완료
        addCompletion(to: habit, daysAgo: 0)
        addCompletion(to: habit, daysAgo: 1)
        addCompletion(to: habit, daysAgo: 2)

        XCTAssertEqual(habit.currentStreak, 3)
    }

    @MainActor
    func test_currentStreak_startingFromYesterday_countsCorrectly() {
        let habit = Habit(name: "어제부터")
        // 오늘 미완료, 어제~그제 완료
        addCompletion(to: habit, daysAgo: 1)
        addCompletion(to: habit, daysAgo: 2)

        XCTAssertEqual(habit.currentStreak, 2)
    }

    @MainActor
    func test_currentStreak_onlyToday_returnsOne() {
        let habit = Habit(name: "오늘만")
        addCompletion(to: habit, daysAgo: 0)

        XCTAssertEqual(habit.currentStreak, 1)
    }

    // MARK: - νₑ 정상 경로 — bestStreak

    @MainActor
    func test_bestStreak_singleCompletion_returnsOne() {
        let habit = Habit(name: "하나")
        addCompletion(to: habit, daysAgo: 5)

        XCTAssertEqual(habit.bestStreak, 1)
    }

    @MainActor
    func test_bestStreak_twoSeparateStreaks_returnsLonger() {
        let habit = Habit(name: "두스트릭")
        // 첫 스트릭: 7~5일 전 (3일)
        addCompletion(to: habit, daysAgo: 7)
        addCompletion(to: habit, daysAgo: 6)
        addCompletion(to: habit, daysAgo: 5)
        // 갭: 4일 전 미완료
        // 두번째 스트릭: 3~0일 전 (4일)
        addCompletion(to: habit, daysAgo: 3)
        addCompletion(to: habit, daysAgo: 2)
        addCompletion(to: habit, daysAgo: 1)
        addCompletion(to: habit, daysAgo: 0)

        XCTAssertEqual(habit.bestStreak, 4)
    }

    // MARK: - νμ 예외 경로 (Error Path)

    @MainActor
    func test_currentStreak_noCompletions_returnsZero() {
        let habit = Habit(name: "빈")
        XCTAssertEqual(habit.currentStreak, 0)
    }

    @MainActor
    func test_bestStreak_noCompletions_returnsZero() {
        let habit = Habit(name: "빈")
        XCTAssertEqual(habit.bestStreak, 0)
    }

    @MainActor
    func test_currentStreak_gapFromToday_returnsZero() {
        let habit = Habit(name: "갭")
        // 3일 전만 완료 (오늘, 어제 미완료)
        addCompletion(to: habit, daysAgo: 3)

        XCTAssertEqual(habit.currentStreak, 0)
    }

    @MainActor
    func test_habitCategoryFromInvalidRawValue_defaultsToOther() {
        let habit = Habit(name: "테스트")
        habit.categoryRawValue = "잘못된값"

        XCTAssertEqual(habit.category, .other)
    }

    // MARK: - ντ 경계 경로 (Edge Case)

    @MainActor
    func test_currentStreak_duplicateSameDay_countsOnce() {
        let habit = Habit(name: "중복")
        // 같은 날 2번 완료
        addCompletion(to: habit, daysAgo: 0)
        addCompletion(to: habit, daysAgo: 0)
        addCompletion(to: habit, daysAgo: 1)

        XCTAssertEqual(habit.currentStreak, 2) // 중복은 무시됨
    }

    @MainActor
    func test_bestStreak_duplicateSameDay_countsOnce() {
        let habit = Habit(name: "중복")
        addCompletion(to: habit, daysAgo: 0)
        addCompletion(to: habit, daysAgo: 0) // 같은 날
        addCompletion(to: habit, daysAgo: 1)

        XCTAssertEqual(habit.bestStreak, 2)
    }

    @MainActor
    func test_bestStreak_longStreak_countsCorrectly() {
        let habit = Habit(name: "장기")
        for i in 0..<30 {
            addCompletion(to: habit, daysAgo: i)
        }

        XCTAssertEqual(habit.bestStreak, 30)
    }
}
