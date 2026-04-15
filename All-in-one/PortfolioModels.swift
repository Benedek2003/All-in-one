//  PortfolioModels.swift
//  All-in-one
//
//  Created to define core data models for portfolio tracking.

import Foundation

/// Kategóriák: bank, részvény, ETF, kriptovaluta, árucikk
enum AssetCategory: String, Codable, CaseIterable, Identifiable {
    case bank = "Bank"
    case stock = "Részvény/ETF"
    case crypto = "Kriptovaluta"
    case commodity = "Árucikk"

    var id: String { self.rawValue }
}

/// Egy eszköz azonosítóval, névvel, kategóriával, mennyiséggel és aktuális árral
struct Asset: Identifiable, Codable {
    let id: UUID
    var name: String
    var category: AssetCategory
    var amount: Double
    var currentPrice: Double
    // Opcionális: devizanem, szimbólum
    var currency: String? = nil
    var symbol: String? = nil

    /// Jelenlegi érték (mennyiség * ár)
    var currentValue: Double {
        amount * currentPrice
    }
}
