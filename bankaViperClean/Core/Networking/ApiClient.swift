//
//  ApiClient.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 4.09.2025.
//

import Foundation
import Alamofire

protocol ApiClientProtocol {
    @discardableResult
    func request<T: Decodable>(
        _ url: URLConvertible,
        method: HTTPMethod,
        parameters: Parameters?,
        headers: HTTPHeaders?,
        completion: @escaping (Result<T, Error>) -> Void
    ) -> DataRequest
}

final class ApiClient: ApiClientProtocol {

    @discardableResult
    func request<T: Decodable>(_ url: URLConvertible,method: HTTPMethod = .get,parameters: Parameters? = nil,headers: HTTPHeaders? = nil,completion: @escaping (Result<T, Error>) -> Void) -> DataRequest {
        AF.request(url, method: method, parameters: parameters, encoding: method == .get ? URLEncoding.default : JSONEncoding.default, headers: headers)
            .validate()
            .responseDecodable(of: T.self) { resp in
                switch resp.result {
                case .success(let value): completion(.success(value))
                case .failure(let err):   completion(.failure(err))
            }
        }
    }
}
