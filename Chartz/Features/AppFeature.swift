//
//  AppFeature.swift
//  Chartz
//
//  Created by Armenak Galoyan on 04.02.26. 

import Foundation
import ComposableArchitecture

struct AppFeature: Reducer {
    struct State: Equatable {
        var market = CoinListFeature.State()
        var watchlist = WatchlistFeature.State()
        var selectedTab: Tab = .market
        
        enum Tab: Equatable { case market, watchlist }
    }
    
    @CasePathable
    enum Action: Equatable {
        case market(CoinListFeature.Action)
        case watchlist(WatchlistFeature.Action)
        case tabSelected(State.Tab)
    }
    
    var body: some Reducer<State, Action> {
        Scope(state: \.market, action: \.market) {
            CoinListFeature()
        }
        Scope(state: \.watchlist, action: \.watchlist) {
            WatchlistFeature()
        }
        Reduce { state, action in
            switch action {
            case let .tabSelected(tab):
                state.selectedTab = tab
                return .none
            case .market, .watchlist:
                return .none
            }
        }
    }
}
