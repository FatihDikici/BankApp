//
//  RatesService.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 4.09.2025.
//

import Foundation
import Alamofire


struct FrankfurterLatest: Decodable{
    
    let amount: Double
    let base: String
    let date: String
    let rates: [String:Double]
}

protocol RatesServiceProtocol{
    
    func fetchLatest(base:String,symbols:[String],completion: @escaping (Result<[String: Double],Error>)->Void)
}


class RatesService: RatesServiceProtocol{
    
    let client: NetworkClient
    var cache: (base: String,symbolsKey: String,rates: [String:Double],ts: Date)?
    
    init(client:NetworkClient){
        self.client = client
    }
    
    func fetchLatest(base: String, symbols: [String], completion: @escaping (Result<[String : Double], Error>) -> Void) {
        
        let key = symbols.sorted().joined(separator: ",")
        if let c = cache, c.base == base, c.symbolsKey == key, Date().timeIntervalSince(c.ts) < 300 {
            completion(.success(c.rates)); return
        }
        
        let url = "https://api.frankfurter.app/latest"
                let params: Parameters = ["from": base, "to": symbols.joined(separator: ",")]

                _ = client.get(url, parameters: params) { (result: Result<FrankfurterLatest, Error>) in
                    switch result {
                    case .success(let dto):
                        self.cache = (base, key, dto.rates, Date())
                        completion(.success(dto.rates))
                    case .failure(let e):
                        completion(.failure(e))
                    }
                }
            }
        }
