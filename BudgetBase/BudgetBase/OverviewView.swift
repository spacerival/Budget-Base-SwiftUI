//
//  OverviewView.swift
//  BudgetBase
//
//  Created by Andrew Lee on 11/27/26.
//

import Foundation
import Charts
import SwiftUI

struct OverviewSummary: Identifiable {
    let title: String
    let value: String
    let detail: String
    let valueColor: Color
    let detailColor: Color

    var id: String { title }
}

struct OverviewView: View {
    @Environment(\.horizontalSizeClass) private var sizeClass
    @ObservedObject var store: TransactionStore
    @State private var chartStyle = ChartStyle.pie

    private var isRegular: Bool {
        sizeClass == .regular
    }

    private var summaries: [OverviewSummary] {
        let totalIncome = store.income.total
        let totalExpenses = store.transactions.spending.total
        let balance = totalIncome - store.expenses.total
        let expenseCount = store.transactions.spending.count
        let topCategory = store.transactions.spending.categoryTotals.first

        return [
            OverviewSummary(
                title: "Total Balance",
                value: balance.formatted(.currency(code: "USD")),
                detail: "Net Balance",
                valueColor: balance < 0 ? .red : .primary,
                detailColor: .green),
            OverviewSummary(
                title: "Total Income",
                value: totalIncome.formatted(.currency(code: "USD")),
                detail: "Income",
                valueColor: .green,
                detailColor: .green),
            OverviewSummary(
                title: "Total Expenses",
                value: totalExpenses.formatted(.currency(code: "USD")),
                detail: expenseCount == 1 ? "1 transaction" : "\(expenseCount) transactions",
                valueColor: .red,
                detailColor: .red),
            OverviewSummary(
                title: "Top Category",
                value: topCategory?.name ?? "None",
                detail: (topCategory?.amount ?? 0).formatted(.currency(code: "USD")),
                valueColor: .primary,
                detailColor: .secondary)
        ]
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Text("Welcome back!")
                    .font(.largeTitle)
                    .bold()
                    .frame(maxWidth: .infinity)

                Text("Track your financials overview")
                    .font(.subheadline)
                    .foregroundStyle(Color(uiColor: .systemGray2))
                    .padding(.top, 4)

                summaryGrid
                    .padding(.top, 16)

                details
                    .padding(.top, 12)
            }
            .padding(16)
        }
        .background(Color(uiColor: .secondarySystemBackground))
    }

    private var summaryGrid: some View {
        let cards = summaries
        let layout = isRegular ? AnyLayout(HStackLayout(spacing: 16)) : AnyLayout(VStackLayout(spacing: 12))

        return layout {
            HStack(spacing: 16) {
                summaryCard(cards[0])
                summaryCard(cards[1])
            }

            HStack(spacing: 16) {
                summaryCard(cards[2])
                summaryCard(cards[3])
            }
        }
    }

    @ViewBuilder
    private var details: some View {
        if isRegular {
            HStack(alignment: .top, spacing: 16) {
                spendingOverview
                    .containerRelativeFrame(.horizontal) { length, _ in
                        (length - 48) * 0.6
                    }

                recentTransactionsSection
                    .containerRelativeFrame(.horizontal) { length, _ in
                        (length - 48) * 0.4
                    }
            }
        } else {
            VStack(spacing: 12) {
                spendingOverview
                recentTransactionsSection
            }
        }
    }

    private func categoryColor(_ category: String) -> Color {
        switch category {
        case "Rent": .blue
        case "Groceries": .green
        case "Utilities": .orange
        case "Dining Out": .pink
        case "Transportation": .teal
        case "Entertainment/Leisure": .purple
        case "Shopping": .yellow
        case "Healthcare": .red
        case "Insurance": .indigo
        case "Education": .brown
        case "Savings Account": .mint
        default: .gray
        }
    }

    private var spendingOverview: some View {
        let totals = store.transactions.spending.categoryTotals

        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Text("Spending Overview")
                    .font(.headline)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Picker("Chart Style", selection: $chartStyle) {
                    ForEach(ChartStyle.allCases) { style in
                        Text(style.rawValue).tag(style)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 100)
            }

            Group {
                if totals.isEmpty {
                    ContentUnavailableView("No spending yet", systemImage: "chart.pie.fill")
                        .frame(height: isRegular ? 260 : 132)
                } else {
                    Chart(totals) { item in
                        if chartStyle == .pie {
                            SectorMark(
                                angle: .value("Spent", item.amount),
                                innerRadius: .ratio(0.5),
                                angularInset: 1)
                                .foregroundStyle(by: .value("Category", item.name))
                        } else {
                            BarMark(x: .value("Category", item.name), y: .value("Spent", item.amount))
                                .foregroundStyle(by: .value("Category", item.name))
                        }
                    }
                    .chartForegroundStyleScale(
                        domain: totals.map(\.name),
                        range: totals.map { categoryColor($0.name) })
                    .chartXAxis(.hidden)
                    .chartLegend(.hidden)
                    .padding(8)
                    .frame(height: isRegular ? 260 : 180)
                }
            }
            .background(Color(uiColor: .secondarySystemBackground), in: .rect(cornerRadius: 8))

            LazyVGrid(
                columns: [GridItem(.flexible(), alignment: .leading), GridItem(.flexible(), alignment: .leading)],
                alignment: .leading,
                spacing: 6) {
                ForEach(totals) { item in
                    Label {
                        Text(item.name)
                    } icon: {
                        Circle()
                            .fill(categoryColor(item.name))
                            .frame(width: 8, height: 8)
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .systemBackground), in: .rect(cornerRadius: 12))
    }

    private var recentTransactionsSection: some View {
        let recent = Array(store.transactions.prefix(3))

        return VStack(alignment: .leading, spacing: 12) {
            Text("Recent Transactions")
                .font(.headline)
                .padding(.horizontal, 4)

            if recent.isEmpty {
                Text("No transactions yet. Add one from the Add tab.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 4)
            }

            VStack(spacing: 8) {
                ForEach(recent) { transaction in
                    HStack(spacing: 8) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(transaction.name)
                                .font(.subheadline.bold())

                            Text(transaction.date.formatted(date: .abbreviated, time: .omitted))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Text(transaction.signedAmountText)
                            .font(.subheadline.bold())
                            .foregroundStyle(transaction.type == .income ? Color.green : Color.red)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color(uiColor: .secondarySystemBackground), in: .rect(cornerRadius: 10))
                }
            }
        }
        .padding(EdgeInsets(
            top: 14,
            leading: 12,
            bottom: 16,
            trailing: 12))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .systemBackground), in: .rect(cornerRadius: 12))
    }

    private func summaryCard(_ summary: OverviewSummary) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(summary.title)
                .font(.footnote)
                .foregroundStyle(.secondary)

            Text(summary.value)
                .font(.title3.bold())
                .foregroundStyle(summary.valueColor)
                .minimumScaleFactor(0.6)
                .lineLimit(1)

            Text(summary.detail)
                .font(.caption2)
                .foregroundStyle(summary.detailColor)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .systemBackground), in: .rect(cornerRadius: 12))
    }
}

#Preview {
    OverviewView(store: TransactionStore(inMemory: true))
}
