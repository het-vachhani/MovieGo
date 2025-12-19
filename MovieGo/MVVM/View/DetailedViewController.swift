//
//  DetailedViewController.swift
//  MovieGo
//
//  Created by Mac on 11/11/25.
//

import UIKit
import CoreData
import Kingfisher

class DetailedViewController: UIViewController {

    @IBOutlet weak var moviePoster: UIImageView!
    @IBOutlet weak var movieTitle: UILabel!
    @IBOutlet weak var ratingLbl: UILabel!
    @IBOutlet weak var releaseDateLbl: UILabel!
    @IBOutlet weak var detailsLbl: UILabel!
    @IBOutlet weak var favBtn: UIButton!
    
    var moviesContainer : Movie?
    
    override func viewDidLoad() {
        super.viewDidLoad()

        setupUI()
        updateBtn()
    }

    func setupUI() {
        movieTitle.text = moviesContainer?.title
        releaseDateLbl.text = "Release: \(moviesContainer?.releaseDate ?? "N/A")"
        ratingLbl.text = "⭐ \(moviesContainer?.voteAverage ?? 0)/10"
        detailsLbl.text = "Description: \(moviesContainer?.overview ?? "")"
        
        let moviePosterImage = URL(string: "\(NetworkConstants.imageUrl)\(moviesContainer?.posterPath ?? "")")
        
        moviePoster.kf.setImage(with: moviePosterImage, placeholder: UIImage(named: "bitcode"))
    }
    
    func updateBtn(){
        let movie = moviesContainer
        
        if CoreDataManager.shared.isFav(id: movie!.id){
            favBtn.setImage(UIImage(systemName: "heart.fill"), for: .normal)
        }else{
            favBtn.setImage(UIImage(systemName: "heart"), for: .normal)
        }
        favBtn.tintColor = .red
    }
    
    @IBAction func favBtn(_ sender: UIButton) {
        let movies = moviesContainer
        
        if CoreDataManager.shared.isFav(id: movies!.id){
            CoreDataManager.shared.removeFav(id: movies!.id)
            favBtn.setImage(UIImage(systemName: "heart"), for: .normal)
        }else{
            CoreDataManager.shared.addFav(movie: movies!)
            favBtn.setImage(UIImage(systemName: "heart.fill"), for: .normal)
        }
        favBtn.tintColor = .red
    }
}

