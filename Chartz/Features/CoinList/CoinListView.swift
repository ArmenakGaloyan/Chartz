//
//  CoinListView.swift
//  Chartz
//
//  Created by Armenak Galoyan on 04.02.26. 

import SwiftUI
import ComposableArchitecture

struct CoinListView: View {
    let store: StoreOf<CoinListFeature>

    var body: some View {
        WithViewStore(self.store, observe: { $0 }) { viewStore in
            NavigationStack {
                content(viewStore: viewStore)
                    .navigationTitle("ChartZ")
                    .searchable(
                        text: viewStore.binding(
                            get: \.searchQuery,
                            send: CoinListFeature.Action.searchQueryChanged
                        ),
                        prompt: "Search coins"
                    )
                    .onAppear { viewStore.send(.onAppear) }
            }
        }
    }

    @ViewBuilder
    private func content(viewStore: ViewStoreOf<CoinListFeature>) -> some View {
        if viewStore.isLoading && viewStore.coins.isEmpty {
            ProgressView("Loading prices...")
        } else if let error = viewStore.errorMessage {
            errorView(error)
        } else {
            List {
                ForEach(viewStore.filteredCoins) { coin in
                    NavigationLink {
                        CoinDetailView(
                            store: Store(
                                initialState: CoinDetailFeature.State(coin: coin)
                            ) {
                                CoinDetailFeature()
                            }
                        )
                    } label: {
                        CoinRow(coin: coin)
                    }
                }
            }
            .listStyle(.plain)
        }
    }

    private func errorView(_ message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundColor(.gray)
            Text(message)
                .multilineTextAlignment(.center)
            Button("Retry") { store.send(.retryButtonTapped) }
                .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}

// MARK: - CoinRow
struct CoinRow: View {
    let coin: Coin

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(coin.name)
                    .font(.headline)
                Text(coin.symbol.uppercased())
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text(coin.currentPrice?.toCurrency() ?? "_")
                    .font(.subheadline)
                    .bold()
                Text(coin.priceChangePercentage24h?.toPercent() ?? "_")
                    .font(.caption)
                    .foregroundColor(coin.priceChangePercentage24h ?? 0 >= 0 ? .green : .red)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Preview
#Preview {
    CoinListView(
        store: Store(initialState: CoinListFeature.State()) {
            CoinListFeature()
        }
    )
}
