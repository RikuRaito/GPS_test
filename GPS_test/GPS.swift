//
//  GPS.swift
//  GPS_test
//
//  Created by 斉藤吏功 on 2025/08/30.
//
import Foundation
import CoreLocation

class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let locationManager = CLLocationManager()
    private var timer: Timer?
    
    @Published var latitude: Double=0.0
    @Published var longitude: Double=0.0
    @Published var userId: String = "112"
    
    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.requestWhenInUseAuthorization()//アプリ使用中のみ許可の場合
        locationManager.requestAlwaysAuthorization()//常に許可を表示
        locationManager.allowsBackgroundLocationUpdates = true
        locationManager.pausesLocationUpdatesAutomatically = false
        locationManager.startUpdatingLocation()//位置情報の更新を開始
    }
    
    //位置情報を更新したときに呼ばれる
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        if let location = locations.last {
            DispatchQueue.main.async {
                self.latitude = location.coordinate.latitude
                self.longitude = location.coordinate.longitude
                
                self.sendLocation(lat: location.coordinate.latitude, lon: location.coordinate.longitude)
            }
        }
    }
    
    //サーバーに送信する関数
    private func sendLocation(lat: Double, lon: Double) {
        guard let url = URL(string: "http://192.168.68.109:5003/api/location") else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = [
            "userID": userId,
            "latitude": lat,
            "longitude": lon,
            "timestamp": Date().timeIntervalSince1970
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("送信エラー: \(error)")
            } else {
                print("送信成功: \(lat), \(lon)")
            }
        }.resume()
    }
    
}
