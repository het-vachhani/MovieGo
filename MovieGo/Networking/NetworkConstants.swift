//
//  Constants.swift
//  MovieGo
//
//  Created by Mac on 07/11/25.
//

struct NetworkConstants{
    static let apiUrl = "https://api.themoviedb.org/3"
    static let apiKey = "c841e4b9f923b2d1b4b5c57141e4c78b"
    static let imageUrl = "https://image.tmdb.org/t/p/w500"
    
    struct EndPoints{
        static let popular = "/movie/popular"
        static let trending = "/trending/movie/day"
        static let search = "/search/movie"
    }
}

