//
//  serverTest.swift
//  GPS_test
//
//  Created by 斉藤吏功 on 2025/08/30.
//

import Foundation

func healthCheck(completion: @escaping (Result<String, Error>) -> Void) {
    guard let url = URL(string: "http://192.168.68.109:5003/api/health") else {
        completion(.failure(NSError(domain: "URL Error", code: -1, userInfo: nil)))
        return
    }
    
    var request = URLRequest(url: url)
    request.httpMethod = "GET"
    
    URLSession.shared.dataTask(with: request) { data, response, error in
        if let error = error {
            completion(.failure(error))
            return
        }
        
        if let data = data, let result = String(data: data, encoding: .utf8) {
            completion(.success(result))
        } else {
            completion(.failure(NSError(domain: "Parse Error", code: -2, userInfo: nil)))
        }
    }.resume()
}

class ServerStatus: ObservableObject {
    @Published var isHealthy: Bool = false
    
    func checkHealth() {
        healthCheck { result in
            DispatchQueue.main.async {
                switch result {
                case .success:
                    self.isHealthy = true
                case .failure:
                    self.isHealthy = false
                }
            }
        }
    }
}
