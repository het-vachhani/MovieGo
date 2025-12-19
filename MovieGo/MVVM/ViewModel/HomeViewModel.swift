//
//  HomeViewModel.swift
//  MovieGo
//
//  Created by Mac on 07/11/25.
//

import Foundation
import UIKit

enum Events{
    case loading
    case loaded
    case stoppedloading
    case error(Error)
}

final class HomeViewModel{
    var movies : [Movie] = []
    var eventHandler : ((Events) -> Void)?
    
    private var currentPage = 1
    private var isLoading = false
    
    func fetch(){
        guard !isLoading else {return}
        isLoading = true
        eventHandler?(.loading)
        
        APIServices.shared.fetchDetails { [weak self] result in
            switch result{
            case.success(let movies):
                self?.movies.append(contentsOf: movies)
                self?.currentPage += 1
                self?.eventHandler?(.loaded)
                
            case.failure(let error):
                self?.eventHandler?(.error(error))
            }
        }
    }
}
