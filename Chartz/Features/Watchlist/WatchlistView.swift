//
//  WatchlistView.swift
//  Chartz
//
//  Created by Armenak Galoyan on 04.02.26. 


import SwiftUI
import ComposableArchitecture

struct WatchlistView: View {
    let store: StoreOf<WatchlistFeature>
    
    var body: some View {
        WithViewStore(self.store, observe: { $0 }) { viewStore in
            NavigationStack {
                Group {
                    if viewStore.favoriteCoins.isEmpty && !viewStore.isLoading {
                        VStack(spacing: 10) {
                            Image(systemName: "heart.slash")
                                .font(.largeTitle)
                                .foregroundColor(.gray)
                            Text("Your watchlist is empty")
                                .foregroundColor(.secondary)
                        }
                    } else {
                        List {
                            ForEach(viewStore.favoriteCoins) { coin in
                                NavigationLink {
                                    CoinDetailView(
                                        store: Store(initialState: CoinDetailFeature.State(coin: coin)) {
                                            CoinDetailFeature()
                                        }
                                    )
                                } label: {
                                    CoinRow(coin: coin)
                                }
                            }
                            .onDelete { indexSet in
                                viewStore.send(.removeFromWatchlist(indexSet))
                            }
                        }
                        .listStyle(.plain)
                    }
                }
                .navigationTitle("Watchlist")
                .onAppear {
                    viewStore.send(.onAppear)
                }
            }
        }
    }
}
