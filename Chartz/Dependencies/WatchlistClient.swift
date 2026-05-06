//
//  WatchlistClient.swift
//  Chartz
//
//  Created by Armenak Galoyan on 04.02.26.

import Foundation
import ComposableArchitecture

struct WatchlistClient {
    var save: @Sendable (Coin) async throws -> Void
    var load: @Sendable () async throws -> [Coin]
    var remove: @Sendable (String) async throws -> Void
}

extension WatchlistClient: DependencyKey {
    static let liveValue: WatchlistClient = {
        let key = "crypto_tracker_watchlist"

        @Sendable func loadCoins() throws -> [Coin] {
            let userDefaults = UserDefaults.standard
            guard let data = userDefaults.data(forKey: key) else { return [] }
            return try JSONDecoder().decode([Coin].self, from: data)
        }

        @Sendable func saveCoins(_ coins: [Coin]) throws {
            let userDefaults = UserDefaults.standard
            let data = try JSONEncoder().encode(coins)
            userDefaults.set(data, forKey: key)
        }

        return Self(
            save: { coin in
                var coins = try loadCoins()
                if !coins.contains(where: { $0.id == coin.id }) {
                    coins.append(coin)
                    try saveCoins(coins)
                }
            },
            load: {
                try loadCoins()
            },
            remove: { id in
                var coins = try loadCoins()
                coins.removeAll(where: { $0.id == id })
                try saveCoins(coins)
            }
        )
    }()

    static let previewValue = Self(
        save: { _ in },
        load: { [.mock] },
        remove: { _ in }
    )
}

extension DependencyValues {
    var watchlistClient: WatchlistClient {
        get { self[WatchlistClient.self] }
        set { self[WatchlistClient.self] = newValue }
    }
}
