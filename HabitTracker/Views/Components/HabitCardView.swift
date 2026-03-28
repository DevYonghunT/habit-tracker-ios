//
//  HabitCardView.swift
//  HabitTracker
//
//  습관 카드 컴포넌트
//

import SwiftUI

/// 습관 카드 뷰 - 체크, 스트릭, 스와이프 액션 포함
struct HabitCardView: View {
    /// 표시할 습관
    let habit: Habit
    /// 완료 여부
    let isCompleted: Bool
    /// 완료 토글 액션
    let onToggle: () -> Void
    /// 편집 액션
    let onEdit: () -> Void
    /// 삭제 액션
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 16) {
            // 체크 버튼
            Button(action: onToggle) {
                Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(isCompleted ? AppColor.success : AppColor.textSecondary)
            }

            // 습관 정보
            VStack(alignment: .leading, spacing: 4) {
                Text(habit.name)
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundStyle(isCompleted ? AppColor.textSecondary : AppColor.textPrimary)
                    .strikethrough(isCompleted)

                HStack(spacing: 12) {
                    // 현재 스트릭
                    Label("\(habit.currentStreak)일", systemImage: "flame.fill")
                        .font(.caption)
                        .foregroundStyle(habit.currentStreak > 0 ? AppColor.coral : AppColor.textSecondary)

                    // 최고 스트릭
                    Label("최고 \(habit.bestStreak)일", systemImage: "trophy.fill")
                        .font(.caption)
                        .foregroundStyle(AppColor.textSecondary)
                }
            }

            Spacer()

            // 리마인더 아이콘
            if habit.reminderEnabled {
                Image(systemName: "bell.fill")
                    .font(.caption)
                    .foregroundStyle(AppColor.teal)
            }
        }
        .padding()
        .background(AppColor.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .contextMenu {
            Button {
                onEdit()
            } label: {
                Label("편집", systemImage: "pencil")
            }

            Button(role: .destructive) {
                onDelete()
            } label: {
                Label("삭제", systemImage: "trash")
            }
        }
    }
}
