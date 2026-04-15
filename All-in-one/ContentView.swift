//
//  ContentView.swift
//  All-in-one
//
//  Created by Mr. Hollister Macbook Pro 16" on 2026. 04. 15..
//

import SwiftUI
import Foundation

struct ExchangeRatesResponse: Decodable {
    let success: Bool?
    let base: String?
    let date: String?
    let rates: [String: Double]?
}

class ExchangeRateService {
    static func fetchRates(base: String = "HUF") async throws -> [String: Double] {
        let url = URL(string: "https://api.exchangerate.host/latest?base=HUF")!
        let (data, _) = try await URLSession.shared.data(from: url)
        // Hibakeresés: printeld ki a JSON-t
        if let str = String(data: data, encoding: .utf8) { print("LETÖLTÖTT JSON:\n", str) }
        let decoded = try JSONDecoder().decode(ExchangeRatesResponse.self, from: data)
        guard let rates = decoded.rates, !rates.isEmpty else {
            throw URLError(.badServerResponse)
        }
        var ratesToHUF: [String: Double] = ["HUF": 1.0]
        for (currency, rateFromHUF) in rates {
            if rateFromHUF > 0 {
                ratesToHUF[currency] = 1.0 / rateFromHUF
            }
        }
        return ratesToHUF
    }
}

struct ContentView: View {
    let assets: [Asset] = [
        Asset(id: UUID(), name: "OTP Bank számla", category: .bank, amount: 1200000, currentPrice: 1, currency: "HUF", symbol: "💳"),
        Asset(id: UUID(), name: "Apple részvény", category: .stock, amount: 5, currentPrice: 190, currency: "USD", symbol: "AAPL"),
        Asset(id: UUID(), name: "Bitcoin", category: .crypto, amount: 0.25, currentPrice: 65000, currency: "USD", symbol: "₿"),
        Asset(id: UUID(), name: "Arany", category: .commodity, amount: 2, currentPrice: 2300, currency: "USD", symbol: "Au")
    ]

    @State private var exchangeRatesToHUF: [String: Double]? = nil
    @State private var loadingError: String? = nil

    func valueInHUF(for asset: Asset) -> Double {
        guard let currency = asset.currency,
              let rates = exchangeRatesToHUF,
              let rate = rates[currency] else { return asset.currentValue }
        return asset.currentValue * rate
    }

    var totalInHUF: Double {
        guard exchangeRatesToHUF != nil else { return 0 }
        return assets.reduce(0) { $0 + valueInHUF(for: $1) }
    }

    var groupedAssets: [(AssetCategory, [Asset])] {
        let dict = Dictionary(grouping: assets, by: { $0.category })
        return AssetCategory.allCases.compactMap { cat in
            guard let assets = dict[cat], !assets.isEmpty else { return nil }
            return (cat, assets)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    VStack(spacing: 4) {
                        Text("Teljes vagyon (HUF)")
                            .font(.title2)
                            .foregroundStyle(.secondary)
                        if let error = loadingError {
                            Text("Hiba az árfolyam letöltésnél: \(error)")
                                .foregroundStyle(.red)
                        } else if let rates = exchangeRatesToHUF {
                            Text("\(totalInHUF, specifier: "%.0f") HUF")
                                .font(.system(size: 38, weight: .bold, design: .rounded))
                                .foregroundStyle(.primary)
                            VStack(alignment: .leading, spacing: 2) {
                                ForEach(rates.sorted(by: { $0.key < $1.key }), id: \.key) { kv in
                                    Text("1 \(kv.key) = \(kv.value, specifier: "%.2f") HUF")
                                        .font(.caption2).foregroundStyle(.secondary)
                                }
                            }
                        } else {
                            Text("Betöltés...")
                                .font(.title3)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 12)

                    if exchangeRatesToHUF != nil {
                        ForEach(groupedAssets, id: \.0) { (category, assets) in
                            VStack(alignment: .leading, spacing: 8) {
                                Text(category.rawValue)
                                    .font(.headline)
                                    .padding(.leading, 8)
                                ForEach(assets) { asset in
                                    HStack {
                                        Text(asset.symbol ?? "").font(.largeTitle)
                                        VStack(alignment: .leading) {
                                            Text(asset.name).font(.headline)
                                        }
                                        Spacer()
                                        VStack(alignment: .trailing) {
                                            Text("\(asset.currentValue, specifier: "%.0f") \(asset.currency ?? "")")
                                                .font(.headline)
                                            Text("(\(valueInHUF(for: asset), specifier: "%.0f") HUF)")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                            Text("Mennyiség: \(asset.amount, specifier: "%.2f")")
                                                .font(.caption)
                                        }
                                    }
                                    .padding(.vertical, 4)
                                    .padding(.horizontal, 8)
                                    .background(Color(.secondarySystemBackground).opacity(0.6))
                                    .cornerRadius(10)
                                }
                            }
                            .padding(.bottom, 10)
                        }
                    }
                }
                .padding(.horizontal)
            }
            .navigationTitle("Portfólió")
        }
        .task {
            do {
                exchangeRatesToHUF = try await ExchangeRateService.fetchRates(base: "HUF")
            } catch {
                loadingError = error.localizedDescription
            }
        }
    }
}

#Preview {
    ContentView()
}
