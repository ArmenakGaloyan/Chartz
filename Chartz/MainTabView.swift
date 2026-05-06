//
//  MainTabView.swift
//  Chartz
//
//  Created by Armenak Galoyan on 04.02.26.


import SwiftUI
import ComposableArchitecture

struct MainTabView: View {
    let store: StoreOf<AppFeature>
    
    var body: some View {
        WithViewStore(self.store, observe: { $0 }) { viewStore in
            TabView(selection: viewStore.binding(
                get: \.selectedTab,
                send: AppFeature.Action.tabSelected
            )) {
                CoinListView(store: self.store.scope(state: \.market, action: \.market))
                    .tabItem {
                        Label("Market", systemImage: "chart.line.uptrend.xyaxis")
                    }
                    .tag(AppFeature.State.Tab.market)
                
                WatchlistView(store: self.store.scope(state: \.watchlist, action: \.watchlist))
                    .tabItem {
                        Label("Watchlist", systemImage: "heart.fill")
                    }
                    .tag(AppFeature.State.Tab.watchlist)
            }
        }
    }
}
