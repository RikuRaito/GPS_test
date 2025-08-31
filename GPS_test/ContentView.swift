//
//  ContentView.swift
//  GPS_test
//
//  Created by 斉藤吏功 on 2025/08/30.
//

import SwiftUI
import CoreLocation

struct ContentView: View {
    @StateObject var locationManager = LocationManager()
    @StateObject var serverStatus = ServerStatus()
    
    
    var body: some View {
        VStack(spacing: 20) {
            HStack{
                Button("ヘルスチェック") {
                    serverStatus.checkHealth()
                }
                Circle()
                    .fill(serverStatus.isHealthy ? Color.green : Color.red)
                    .frame(width: 20, height: 20)
            }
            Text("現在地情報")
                .font(.title)
            Text("緯度: \(locationManager.latitude)")
            Text("経度: \(locationManager.longitude)")
            
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
