//
//  TrendingViewController.swift
//  MovieGo
//
//  Created by Mac on 17/11/25.
//

import UIKit
import Kingfisher

class TrendingViewController: UIViewController {
    
    @IBOutlet weak var trendingCollectionView: UICollectionView!
    
    var viewModel = TrendingViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        initiateCollection()
        registerCell()
        fetchApi()
        bindViewModel()
    }
    
    func initiateCollection(){
        trendingCollectionView.dataSource = self
        trendingCollectionView.delegate = self
    }
    
    func registerCell(){
        let uiNib = UINib(nibName: "TrendingCollectionViewCell", bundle: nil)
        trendingCollectionView.register(uiNib, forCellWithReuseIdentifier: "TrendingCollectionViewCell")
    }
    
    func fetchApi(){
        viewModel.fetchTrending()
    }
    
    func bindViewModel(){
        viewModel.eventHandler = {[weak self] event in
            switch event{
            case.loading:
                print("loading.....")
                
            case.loaded:
                DispatchQueue.main.async {
                    self?.trendingCollectionView.reloadData()
                }
                
            case.stoppedloading:
                print("stop loading......")
                
            case.error(_):
                print("Error")
            }
        }
    }
}
extension TrendingViewController : UICollectionViewDataSource{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return viewModel.trendingMovie.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = trendingCollectionView.dequeueReusableCell(withReuseIdentifier: "TrendingCollectionViewCell", for: indexPath) as! TrendingCollectionViewCell
        
        let trendingMovies = viewModel.trendingMovie[indexPath.item]
        cell.trendingMovieTitle.text = trendingMovies.title
        let trimmedData = trendingMovies.posterPath?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let trendingMoviePosterUrl = "\(NetworkConstants.imageUrl)\(trimmedData)"
        let trendingMoviePosters = URL(string: trendingMoviePosterUrl)
        cell.trendingMoviePoster.kf.setImage(with: trendingMoviePosters, placeholder: UIImage(named: "bitcode"))
        
        return cell
    }
}

extension TrendingViewController : UICollectionViewDelegate{
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let vc = self.storyboard?.instantiateViewController(identifier: "DetailedViewController") as! DetailedViewController
        
        let selectedMovie = viewModel.trendingMovie[indexPath.item]
        vc.moviesContainer = selectedMovie
        
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

extension TrendingViewController : UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let spacing: CGFloat = 10
        let itemsPerRow: CGFloat = 3
        let totalSpacing = (itemsPerRow - 1) * spacing
        let cellWidth = (collectionView.frame.width - totalSpacing) / itemsPerRow
        return CGSize(width: cellWidth, height: cellWidth * 2.6)
    }
}
