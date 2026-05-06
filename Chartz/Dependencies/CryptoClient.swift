//
//  CryptoClient.swift
//  Chartz
//
//  Created by Armenak Galoyan on 04.02.26.

import Foundation
import ComposableArchitecture

struct CryptoClient {
    var fetchCoins: @Sendable () async throws -> [Coin]
    var fetchDetail: @Sendable (_ id: String) async throws -> CoinDetail
}

extension CryptoClient: DependencyKey {
    static let liveValue = Self(
        fetchCoins: {
            let url = URL(string: "https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&order=market_cap_desc&per_page=100&page=1&sparkline=false&price_change_percentage=24h")!
            let (data, _) = try await URLSession.shared.data(from: url)
            return try JSONDecoder().decode([Coin].self, from: data)
        },
        fetchDetail: { id in
            let url = URL(string: "https://api.coingecko.com/api/v3/coins/\(id)?localization=false&tickers=false&market_data=true&community_data=false&developer_data=false&sparkline=true")!
            let (data, _) = try await URLSession.shared.data(from: url)
            let response = try JSONDecoder().decode(CoinDetailResponse.self, from: data)
            return response.toModel
        }
    )
    
    // Dummy data for Previews
    static let previewValue = Self(
        fetchCoins: { [.mock, .bitcoin] },
        fetchDetail: { _ in .mock }
    )
}

extension DependencyValues {
    var cryptoClient: CryptoClient {
        get { self[CryptoClient.self] }
        set { self[CryptoClient.self] = newValue }
    }
}

// MARK: - Dummy data for Previews
extension Coin {
    static let mock = Coin(id: "ethereum", symbol: "eth", name: "Ethereum", image: nil, currentPrice: 2500.0, priceChangePercentage24h: 1.2)
    static let bitcoin = Coin(id: "bitcoin", symbol: "btc", name: "Bitcoin", image: nil, currentPrice: 60000.0, priceChangePercentage24h: -0.5)
}

extension CoinDetail {
    static let mock = CoinDetail(
        id: "ethereum",
        description: "Ethereum is a decentralized, open-source blockchain with smart contract functionality.",
        marketCap: 300000000000,
        totalVolume: 15000000000,
        sparklineData: [2400, 2450, 2420, 2500, 2550, 2480, 2500]
    )
}
