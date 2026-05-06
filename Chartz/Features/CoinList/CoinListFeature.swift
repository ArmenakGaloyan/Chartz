//
//  CoinListFeature.swift
//  Chartz
//
//  Created by Armenak Galoyan on 04.02.26. 

import Foundation
import ComposableArchitecture

struct CoinListFeature: Reducer {
    struct State: Equatable {
        var coins: IdentifiedArrayOf<Coin> = []
        var isLoading: Bool = false
        var searchQuery: String = ""
        var errorMessage: String?

        var filteredCoins: IdentifiedArrayOf<Coin> {
            searchQuery.isEmpty ? coins : coins.filter {
                $0.name.lowercased().contains(searchQuery.lowercased()) ||
                $0.symbol.lowercased().contains(searchQuery.lowercased())
            }
        }
    }

    enum Action: Equatable {
        case onAppear
        case retryButtonTapped
        case fetchCoinsResponse(Result<[Coin], AppError>)
        case searchQueryChanged(String)
    }

    @Dependency(\.cryptoClient) var cryptoClient

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                guard state.coins.isEmpty else { return .none }
                state.isLoading = true
                state.errorMessage = nil
                return fetchCoins()

            case .retryButtonTapped:
                state.isLoading = true
                state.errorMessage = nil
                return fetchCoins()

            case let .fetchCoinsResponse(.success(coins)):
                state.isLoading = false
                state.coins = IdentifiedArrayOf(uniqueElements: coins)
                return .none

            case let .fetchCoinsResponse(.failure(error)):
                state.isLoading = false
                state.errorMessage = error.message
                return .none

            case let .searchQueryChanged(query):
                state.searchQuery = query
                return .none
            }
        }
    }

    private func fetchCoins() -> Effect<Action> {
        return .run { send in
            do {
                let coins = try await cryptoClient.fetchCoins()
                await send(.fetchCoinsResponse(.success(coins)))
            } catch {
                await send(.fetchCoinsResponse(.failure(AppError(message: error.localizedDescription))))
            }
        }
    }
}
