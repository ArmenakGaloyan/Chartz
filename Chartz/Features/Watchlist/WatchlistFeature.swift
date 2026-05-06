//
//  WatchlistFeature.swift
//  Chartz
//
//  Created by Armenak Galoyan on 04.02.26. 


import Foundation
import ComposableArchitecture

struct WatchlistFeature: Reducer {
    struct State: Equatable {
        var favoriteCoins: IdentifiedArrayOf<Coin> = []
        var isLoading: Bool = false
    }
    
    enum Action: Equatable {
        case onAppear
        case fetchWatchlistResponse(Result<[Coin], AppError>)
        case removeFromWatchlist(IndexSet)
    }
    
    @Dependency(\.watchlistClient) var watchlistClient
    
    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                state.isLoading = true
                return .run { send in
                    do {
                        let coins = try await watchlistClient.load()
                        await send(.fetchWatchlistResponse(.success(coins)))
                    } catch {
                        await send(.fetchWatchlistResponse(.failure(AppError(message: "Failed to load favorites"))))
                    }
                }
                
            case let .fetchWatchlistResponse(.success(coins)):
                state.isLoading = false
                state.favoriteCoins = IdentifiedArrayOf(uniqueElements: coins)
                return .none
                
            case .fetchWatchlistResponse(.failure):
                state.isLoading = false
                return .none
                
            case let .removeFromWatchlist(indexSet):
                let idsToRemove = indexSet.map { state.favoriteCoins[$0].id }
                state.favoriteCoins.remove(atOffsets: indexSet)
                
                return .run { _ in
                    for id in idsToRemove {
                        try await watchlistClient.remove(id)
                    }
                }
            }
        }
    }
}
