//
//  Coin.swift
//  Chartz
//
//  Created by Armenak Galoyan on 04.02.26. 

import Foundation

struct AppError: Error, Equatable {
    let message: String
}

// MARK: - Coin Model
struct Coin: Identifiable, Codable, Equatable {
    let id: String
    let symbol: String
    let name: String
    let image: URL?
    let currentPrice: Double? 
    let priceChangePercentage24h: Double?
    
    enum CodingKeys: String, CodingKey {
        case id, symbol, name, image
        case currentPrice = "current_price"
        case priceChangePercentage24h = "price_change_percentage_24h"
    }
    
    var displayPrice: Double { currentPrice ?? 0.0 }
    var displayChange: Double { priceChangePercentage24h ?? 0.0 }
}

// MARK: - Coin Detail Model
struct CoinDetail: Equatable {
    let id: String
    let description: String
    let marketCap: Double
    let totalVolume: Double
    let sparklineData: [Double]
}

// MARK: - API DTOs
struct CoinDetailResponse: Codable {
    let id: String
    let description: Description?
    let marketData: MarketData?

    enum CodingKeys: String, CodingKey {
        case id
        case description
        case marketData = "market_data"
    }
    
    struct Description: Codable {
        let en: String?
    }
    
    struct MarketData: Codable {
        let marketCap: [String: Double?]?
        let totalVolume: [String: Double?]?
        let sparkline7d: Sparkline7d?
        
        enum CodingKeys: String, CodingKey {
            case marketCap = "market_cap"
            case totalVolume = "total_volume"
            case sparkline7d = "sparkline_7d"
        }
    }
    
    struct Sparkline7d: Codable {
        let price: [Double]?
    }
    
    var toModel: CoinDetail {
        CoinDetail(
            id: id,
            description: description?.en ?? "No description available.",
            marketCap: (marketData?.marketCap?["usd"] ?? 0) ?? 0.0,
            totalVolume: (marketData?.totalVolume?["usd"] ?? 0) ?? 0.0,
            sparklineData: marketData?.sparkline7d?.price ?? []
        )
    }
}

extension String {
    func toDouble() -> Double {
        return Double(self) ?? 0.0
    }
}
