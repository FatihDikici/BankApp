//
//  NetworkClient.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 4.09.2025.
//

import Foundation
import Alamofire

protocol NetworkClient{
    @discardableResult
    func get<T: Decodable>(_ url: URLConvertible,parameters: Parameters?,completion: @escaping (Result<T,Error>)->Void) -> DataRequest
}

final class AFNetworkClient: NetworkClient{
   
    @discardableResult
    
    func get<T: Decodable>(_ url: URLConvertible,parameters: Parameters?,completion: @escaping (Result<T, Error>) -> Void) -> DataRequest {
        return AF.request(url,method: .get,parameters: parameters)
            .validate(statusCode: 200..<300)
            .responseDecodable(of: T.self) { resp in
                switch resp.result{
                case .failure(let err):
                    completion(.failure(err))
                case .success(let value):
                    completion(.success(value))
            }
        }
    }
}
