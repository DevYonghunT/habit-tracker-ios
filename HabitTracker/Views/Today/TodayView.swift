//
//  TodayView.swift
//  HabitTracker
//
//  오늘 탭 메인 뷰 - 습관 체크리스트
//

import SwiftUI
import SwiftData

/// 오늘 탭 - 습관 체크리스트 뷰
struct TodayView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Habit.sortOrder) private var habits: [Habit]
    @State private var viewModel = TodayViewModel()
    /// 공유 PremiumService 인스턴스 사용 (앱 전체에서 단일 인스턴스)
    @ObservedObject private var premiumService = PremiumService.shared

    var body: some View {
        NavigationStack {
            todayContent
                .navigationTitle("오늘")
                .toolbar { addButton }
                .sheet(isPresented: $viewModel.showingAddSheet) {
                    AddEditHabitView(habit: viewModel.editingHabit)
                }
                .alert("프리미엄 필요", isPresented: $viewModel.showingPremiumAlert) {
                    Button("확인", role: .cancel) { }
                } message: {
                    Text("무료 버전은 최대 \(AppConstants.freeHabitLimit)개의 습관만 추가할 수 있습니다. 프리미엄으로 업그레이드하세요!")
                }
        }
    }

    /// 메인 콘텐츠
    private var todayContent: some View {
        ZStack {
            AppColor.background.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 20) {
                    completionHeader
                    habitsList
                }
                .padding()
            }
        }
    }

    /// 습관 목록 (카테고리별) 또는 빈 상태
    @ViewBuilder
    private var habitsList: some View {
        if habits.isEmpty {
            emptyStateView
        } else {
            ForEach(HabitCategory.allCases) { category in
                let filtered = habits.filter { $0.category == category }
                if !filtered.isEmpty {
                    categorySection(category: category, habits: filtered)
                }
            }
        }
    }

    /// 추가 버튼 (툴바)
    private var addButton: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Button {
                handleAddTap()
            } label: {
                Image(systemName: "plus.circle.fill")
                    .foregroundStyle(AppColor.teal)
                    .font(.title2)
            }
        }
    }

    /// 추가 버튼 탭 핸들러
    private func handleAddTap() {
        if viewModel.canAddHabit(currentCount: habits.count, isPremium: premiumService.premiumStatus.isActive) {
            viewModel.editingHabit = nil
            viewModel.showingAddSheet = true
        } else {
            viewModel.showingPremiumAlert = true
        }
    }

    /// 달성률 헤더
    private var completionHeader: some View {
        let rate = viewModel.completionRate(for: habits)
        return VStack(spacing: 8) {
            Text(viewModel.selectedDate.formatted(as: "M월 d일 EEEE"))
                .font(.subheadline)
                .foregroundStyle(AppColor.textSecondary)

            Text("\(Int(rate * 100))%")
                .font(.system(size: 48, weight: .bold, design: .rounded))
                .foregroundStyle(AppColor.teal)

            Text("달성률")
                .font(.caption)
                .foregroundStyle(AppColor.textSecondary)

            ProgressView(value: rate)
                .tint(AppColor.teal)
                .scaleEffect(y: 2)
                .padding(.horizontal, 40)
        }
        .padding(.vertical, 16)
    }

    /// 카테고리 섹션
    private func categorySection(category: HabitCategory, habits: [Habit]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            categorySectionHeader(category: category)
            ForEach(habits) { habit in
                habitCard(for: habit)
            }
        }
    }

    /// 카테고리 헤더
    private func categorySectionHeader(category: HabitCategory) -> some View {
        HStack(spacing: 8) {
            Image(systemName: category.iconName)
                .foregroundStyle(AppColor.categoryColor(for: category))
            Text(category.rawValue)
                .font(.headline)
                .foregroundStyle(AppColor.textPrimary)
        }
    }

    /// 개별 습관 카드
    private func habitCard(for habit: Habit) -> some View {
        HabitCardView(
            habit: habit,
            isCompleted: habit.isCompleted(on: viewModel.selectedDate),
            onToggle: {
                withAnimation(.spring(response: 0.3)) {
                    viewModel.toggleCompletion(for: habit, context: modelContext)
                }
            },
            onEdit: {
                viewModel.editingHabit = habit
                viewModel.showingAddSheet = true
            },
            onDelete: {
                viewModel.deleteHabit(habit, context: modelContext)
            }
        )
    }

    /// 빈 상태 뷰
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "plus.circle.dashed")
                .font(.system(size: 60))
                .foregroundStyle(AppColor.textSecondary)

            Text("습관을 추가해보세요!")
                .font(.title3)
                .foregroundStyle(AppColor.textSecondary)

            Text("오른쪽 상단의 + 버튼을 눌러\n새 습관을 만들 수 있습니다")
                .font(.caption)
                .foregroundStyle(AppColor.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 60)
    }
}
