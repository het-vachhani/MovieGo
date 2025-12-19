//
//  SearchViewModel.swift
//  MovieGo
//
//  Created by Mac on 17/11/25.
//

import Foundation

final class SearchViewModel{
    
    var searchedMovie : [Movie] = []
    var similarMovies : [Movie] = []
    var popularMovies : [Movie] = []
    var trendingMovies : [Movie] = []
    
    var eventHandler : ((Events) -> Void)?
    
    func searchMovies(query: String){
        let queryEncoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)
        
        let urlString = "\(NetworkConstants.apiUrl)\(NetworkConstants.EndPoints.search)?api_key=\(NetworkConstants.apiKey)&query=\(queryEncoded ?? "")"
        let url = URL(string: urlString)
        
        let dataTask = URLSession.shared.dataTask(with: url!) { data, res, err in
            let searchedData = try! JSONDecoder().decode(MovieResponse.self, from: data!)
            self.searchedMovie = searchedData.results!
            self.eventHandler?(.loaded)
        }
        dataTask.resume()
    }
    
    func fetchPopular(){
        let urlString = "\(NetworkConstants.apiUrl)\(NetworkConstants.EndPoints.popular)?api_key=\(NetworkConstants.apiKey)"
        let url = URL(string: urlString)
        
        let dataTask = URLSession.shared.dataTask(with: url!) { data, res, err in
            let popularMovies = try! JSONDecoder().decode(MovieResponse.self, from: data!)
            self.popularMovies.append(contentsOf: popularMovies.results!)
        }
        dataTask.resume()
    }
    
    func fetchTrending() {
        let urlString = "\(NetworkConstants.apiUrl)\(NetworkConstants.EndPoints.trending)?api_key=\(NetworkConstants.apiKey)"
        let url = URL(string: urlString)!
        
        let dataTask = URLSession.shared.dataTask(with: url) { data, res, err in
            let response = try! JSONDecoder().decode(MovieResponse.self, from: data!)
            self.trendingMovies = response.results ?? []
            self.eventHandler?(.loaded)
        }
        dataTask.resume()
    }
    
    func fetchSimilar(movieId: Int) {
        let urlString = "\(NetworkConstants.apiUrl)/movie/\(movieId)/similar?api_key=\(NetworkConstants.apiKey)"
        let url = URL(string: urlString)!
        
        let dataTask = URLSession.shared.dataTask(with: url) { data, res, err in
            let response = try! JSONDecoder().decode(MovieResponse.self, from: data!)
            self.similarMovies = response.results ?? []
            self.eventHandler?(.loaded)
        }
        dataTask.resume()
    }
}
