//
//  CoinDetailFeature.swift
//  Chartz
//
//  Created by Armenak Galoyan on 04.02.26. 
import Foundation
import ComposableArchitecture

struct CoinDetailFeature: Reducer {
    struct State: Equatable {
        let coin: Coin
        var detail: CoinDetail?
        var isLoading: Bool = false
        var isFavorite: Bool = false
        var errorMessage: String?
    }
    
    enum Action: Equatable {
        case onAppear
        case fetchDetailResponse(Result<CoinDetail, AppError>)
        case toggleFavorite
        case checkFavoriteResponse(Bool)
        case favoriteActionResponse(Result<Bool, AppError>)
    }
    
    @Dependency(\.cryptoClient) var cryptoClient
    @Dependency(\.watchlistClient) var watchlistClient
    
    func reduce(into state: inout State, action: Action) -> Effect<Action> {
            switch action {
            case .onAppear:
                state.isLoading = true
                state.errorMessage = nil
                let coinId = state.coin.id
                return .run { send in
                    let favorites = (try? await watchlistClient.load()) ?? []
                    await send(.checkFavoriteResponse(favorites.contains(where: { $0.id == coinId })))
                    do {
                        let detail = try await cryptoClient.fetchDetail(coinId)
                        await send(.fetchDetailResponse(.success(detail)))
                    } catch {
                        await send(.fetchDetailResponse(.failure(AppError(message: error.localizedDescription))))
                    }
                }
                
            case let .fetchDetailResponse(.success(detail)):
                state.isLoading = false
                state.detail = detail
                return .none
                
            case let .fetchDetailResponse(.failure(error)):
                state.isLoading = false
                state.errorMessage = error.message
                return .none
                
            case let .checkFavoriteResponse(isFavorite):
                state.isFavorite = isFavorite
                return .none
                
            case .toggleFavorite:
                state.isFavorite.toggle()
                let coin = state.coin
                let wasFavorite = !state.isFavorite
                return .run { send in
                    if wasFavorite {
                        try await watchlistClient.remove(coin.id)
                    } else {
                        try await watchlistClient.save(coin)
                    }
                } catch: { error, send in
                    await send(.favoriteActionResponse(.failure(AppError(message: error.localizedDescription))))
                }
                
            case .favoriteActionResponse:
                return .none
            }
    }
}
