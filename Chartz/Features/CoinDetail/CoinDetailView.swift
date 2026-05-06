//
//  CoinDetailView.swift
//  Chartz
//
//  Created by Armenak Galoyan on 04.02.26. 


import SwiftUI
import ComposableArchitecture
import Charts

struct CoinDetailView: View {
    let store: StoreOf<CoinDetailFeature>
    
    var body: some View {
        WithViewStore(self.store, observe: { $0 }) { viewStore in
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    headerSection(coin: viewStore.coin)
                    
                    if let detail = viewStore.detail {
                        chartSection(coin: viewStore.coin, data: detail.sparklineData)
                        
                        metadataSection(detail)
                        
                        descriptionSection(coinName: viewStore.coin.name, text: detail.description)
                    } else if viewStore.isLoading {
                        ProgressView()
                            .frame(maxWidth: .infinity, minHeight: 200)
                    } else if let error = viewStore.errorMessage {
                        Text(error)
                            .foregroundColor(.red)
                            .padding()
                    }
                }
                .padding()
            }
            .navigationTitle(viewStore.coin.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewStore.send(.toggleFavorite)
                    } label: {
                        Image(systemName: viewStore.isFavorite ? "heart.fill" : "heart")
                            .foregroundColor(viewStore.isFavorite ? .red : .gray)
                    }
                }
            }
            .onAppear {
                viewStore.send(.onAppear)
            }
        }
    }
    
    private func headerSection(coin: Coin) -> some View {
        VStack(alignment: .leading) {
            Text(coin.currentPrice?.toCurrency() ?? "_")
                .font(.system(size: 34, weight: .bold))
            
            Text(coin.priceChangePercentage24h?.toPercent() ?? "_")
                .font(.title3)
                .foregroundColor(coin.priceChangePercentage24h ?? 0 >= 0 ? .green : .red)
        }
    }
    
    private func chartSection(coin: Coin, data: [Double]) -> some View {
        VStack(alignment: .leading) {
            Text("Last 7 Days")
                .font(.headline)
                .padding(.bottom, 5)
            
            Chart {
                ForEach(Array(data.enumerated()), id: \.offset) { index, value in
                    LineMark(
                        x: .value("Index", index),
                        y: .value("Price", value)
                    )
                    .foregroundStyle(coin.priceChangePercentage24h ?? 0 >= 0 ? .green : .red)
                }
            }
            .frame(height: 200)
            .chartXAxis(.hidden)
            .chartYScale(domain: (data.min() ?? 0)...(data.max() ?? 0))
        }
    }
    
    private func metadataSection(_ detail: CoinDetail) -> some View {
        HStack {
            VStack(alignment: .leading) {
                Text("Market Cap")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(detail.marketCap.toCurrency())
                    .font(.subheadline).bold()
            }
            Spacer()
            VStack(alignment: .trailing) {
                Text("Volume (24h)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(detail.totalVolume.toCurrency())
                    .font(.subheadline).bold()
            }
        }
        .padding()
        .background(Color.secondary.opacity(0.1))
        .cornerRadius(10)
    }
    
    private func descriptionSection(coinName: String, text: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("About \(coinName)")
                .font(.headline)
            Text(text.strippingHTML())
                .font(.body)
                .foregroundColor(.secondary)
        }
    }
}

extension Double {
    func toCurrency() -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: NSNumber(value: self)) ?? "$0.00"
    }
    
    func toPercent() -> String {
        return String(format: "%.2f%%", self)
    }
}

extension String {
    func strippingHTML() -> String {
        return self.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        CoinDetailView(
            store: Store(initialState: CoinDetailFeature.State(coin: .mock)) {
                CoinDetailFeature()
            }
        )
    }
}
