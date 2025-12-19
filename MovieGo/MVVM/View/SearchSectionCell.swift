//
//  SearchSectionCell.swift
//  MovieGo
//
//  Created by Mac on 20/11/25.
//

import UIKit
import Foundation
import Kingfisher

class SearchSectionCell: UITableViewCell {

    @IBOutlet weak var headingLbl: UILabel!
    @IBOutlet weak var movieImgCollectionView: UICollectionView!
    
    var movies : [Movie] = []
    var onMovieTapped : ((Movie) -> Void)?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        initiateCollection()
        registerCell()
    }

    func initiateCollection (){
        movieImgCollectionView.dataSource = self
        movieImgCollectionView.delegate = self
    }
    
    func registerCell (){
        let uiNib = UINib(nibName: "SearchMovieItemCell", bundle: nil)
        movieImgCollectionView.register(uiNib, forCellWithReuseIdentifier: "SearchMovieItemCell")
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
}

extension SearchSectionCell : UICollectionViewDataSource{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return movies.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = movieImgCollectionView.dequeueReusableCell(withReuseIdentifier: "SearchMovieItemCell", for: indexPath) as! SearchMovieItemCell
        
        let movie = movies[indexPath.item]
        let url = "\(NetworkConstants.imageUrl)\(movie.posterPath ?? "")"
        let urlString = URL(string: url)
        cell.MoviePoster.kf.setImage(with: urlString, placeholder: UIImage(named: "bitcode"))
        
        return cell
    }
}

extension SearchSectionCell : UICollectionViewDelegate{
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let movie = movies[indexPath.item]
        onMovieTapped?(movie)
    }
}

extension SearchSectionCell : UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width : CGFloat = 120
        let height = width * 1.5
        return CGSize(width: width, height: height)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
}
