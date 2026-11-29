//
//  BudgetCategories.swift
//  BudgetBase
//
//  Created by Andrew Lee on 11/17/26.
//

import Foundation

enum SpendingGroup: String, CaseIterable, Identifiable {
    case needs = "Needs"
    case wants = "Wants"
    case savings = "Savings"
    
    var id: String { rawValue }
    
    var share: Double {
        switch self {
        case .needs: 0.5
        case .wants: 0.3
        case .savings: 0.2
        }
    }
    
    var categories: Set<String> {
        switch self {
        case .needs: ["Rent", "Groceries", "Utilities", "Insurance", "Transportation", "Healthcare", "Education"]
        case .wants: ["Dining Out", "Entertainment/Leisure", "Shopping", "Other"]
        case .savings: ["Savings Account"]
        }
    }
}

enum ZeroBasedCategory: String, CaseIterable, Identifiable {
    case livingEssenetials = "Living Essentials"
    case financialObligations = "Financial Obligations"
    case transportation = "Transportation"
    case lifestyle = "Lifestyle"
    case growthAndHealth = "Growth & Health"
    case savingsAndInvestments = "Savings & Investments"
    
    var id: String { rawValue }
    
    var categories: Set<String> {
        switch self {
        case .livingEssenetials: ["Rent", "Groceries", "Utilities"]
        case .financialObligations: ["Insurance"]
        case .transportation: ["Transportation"]
        case .lifestyle: ["Dining Out", "Entertainment/Leisure", "Shopping", "Other"]
        case .growthAndHealth: ["Healthcare", "Education"]
        case .savingsAndInvestments: ["Savings Account"]
        }
    }
    
    var defaultAmount: Double {
        0
    }
}
    
enum TimeRange: String, CaseIterable, Identifiable {
    case week = "Week"
    case month = "Month"
    case year = "Year"
    
    var id: String { rawValue }
    
    var periodName: String {
        switch self {
        case .week: "Weekly"
        case .month: "Monthly"
        case .year: "Yearly"
        }
    }
    
    var component: Calendar.Component {
        switch self {
        case .week: .weekOfYear
        case .month: .month
        case .year: .year
        }
    }
    
    var periodCount: Int {
        switch self {
        case .week: 8
        case .month: 6
        case .year: 5
        }
    }
}

enum ChartStyle: String, CaseIterable, Identifiable {
    case pie = "Pie"
    case bar = "Bar"
    
    var id: String { rawValue }
}
