//
//  Currency.swift
//  Travel Planner
//

import Foundation

enum Currency: String, Codable, CaseIterable, Identifiable {
    case usd = "USD"
    case eur = "EUR"
    case gbp = "GBP"
    case ugx = "UGX"
    case kes = "KES"
    case tzs = "TZS"
    case rwf = "RWF"
    case jpy = "JPY"
    case cny = "CNY"
    case inr = "INR"
    case aed = "AED"
    case zar = "ZAR"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .usd: return "$"
        case .eur: return "€"
        case .gbp: return "£"
        case .ugx: return "USh"
        case .kes: return "KSh"
        case .tzs: return "TSh"
        case .rwf: return "FRw"
        case .jpy: return "¥"
        case .cny: return "¥"
        case .inr: return "₹"
        case .aed: return "د.إ"
        case .zar: return "R"
        }
    }

    var name: String {
        switch self {
        case .usd: return "US Dollar"
        case .eur: return "Euro"
        case .gbp: return "British Pound"
        case .ugx: return "Ugandan Shilling"
        case .kes: return "Kenyan Shilling"
        case .tzs: return "Tanzanian Shilling"
        case .rwf: return "Rwandan Franc"
        case .jpy: return "Japanese Yen"
        case .cny: return "Chinese Yuan"
        case .inr: return "Indian Rupee"
        case .aed: return "UAE Dirham"
        case .zar: return "South African Rand"
        }
    }

    var flag: String {
        switch self {
        case .usd: return "🇺🇸"
        case .eur: return "🇪🇺"
        case .gbp: return "🇬🇧"
        case .ugx: return "🇺🇬"
        case .kes: return "🇰🇪"
        case .tzs: return "🇹🇿"
        case .rwf: return "🇷🇼"
        case .jpy: return "🇯🇵"
        case .cny: return "🇨🇳"
        case .inr: return "🇮🇳"
        case .aed: return "🇦🇪"
        case .zar: return "🇿🇦"
        }
    }

    // Approximate exchange rates to USD (for display purposes)
    var exchangeRateToUSD: Double {
        switch self {
        case .usd: return 1.0
        case .eur: return 1.08
        case .gbp: return 1.27
        case .ugx: return 0.00027
        case .kes: return 0.0078
        case .tzs: return 0.00039
        case .rwf: return 0.00077
        case .jpy: return 0.0067
        case .cny: return 0.14
        case .inr: return 0.012
        case .aed: return 0.27
        case .zar: return 0.055
        }
    }

    func convert(_ amount: Double, to target: Currency) -> Double {
        let usdAmount = amount * exchangeRateToUSD
        return usdAmount / target.exchangeRateToUSD
    }

    func format(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = rawValue
        formatter.currencySymbol = symbol
        formatter.maximumFractionDigits = self == .jpy ? 0 : 2
        return formatter.string(from: NSNumber(value: amount)) ?? "\(symbol)\(amount)"
    }
}
