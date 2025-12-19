//
//  APIHelper.swift
//  MovieGo
//
//  Created by Mac on 07/11/25.
//

import Foundation
import UIKit

enum dataError : Error{
    case invaildURL
    case invalidResponse
    case invalidDecoding
    case network(Error)
}

typealias movieCompletionHandler = (Result<[Movie], dataError>) -> Void

final class APIServices{
    static let shared = APIServices()
    
    private init() {}
    
    func fetchDetails(completionHandler : @escaping movieCompletionHandler){
        let urlString = "\(NetworkConstants.apiUrl)\(NetworkConstants.EndPoints.popular)?api_key=\(NetworkConstants.apiKey)"

        let url = URL(string: urlString)
        
        let dataTask = URLSession.shared.dataTask(with: url!) { data, res, err in
            do{
                let movieResponse = try JSONDecoder().decode(MovieResponse.self, from: data!)
                completionHandler(.success(movieResponse.results ?? []))
            }catch{
                completionHandler(.failure(.invalidDecoding))
            }
        }
        dataTask.resume()
    }
}
