//
//  TrendingViewModel.swift
//  MovieGo
//
//  Created by Mac on 17/11/25.
//

import Foundation

final class TrendingViewModel{
    
    var trendingMovie : [Movie] = []
    var eventHandler : ((Events) -> Void)?
    
    func fetchTrending(){
        let urlString = "\(NetworkConstants.apiUrl)\(NetworkConstants.EndPoints.trending)?api_key=\(NetworkConstants.apiKey)"
        
        let url = URL(string: urlString)
        
        eventHandler?(.loading)
        
        let dataTask = URLSession.shared.dataTask(with: url!) { data, res, err in
            let trendingData = try! JSONDecoder().decode(MovieResponse.self, from: data!)
            self.trendingMovie.append(contentsOf: trendingData.results!)
            self.eventHandler?(.loaded)
        }
        dataTask.resume()
    }
}
