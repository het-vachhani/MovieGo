//
//  FavouriteViewController.swift
//  MovieGo
//
//  Created by Mac on 17/11/25.
//

import UIKit
import CoreData
import Kingfisher

class FavouriteViewController: UIViewController {

    @IBOutlet weak var favouriteCollectionVIew: UICollectionView!
    
    var favMov : [FavouriteMovie] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()

        initiateCollection()
        registerCell()
    }
    override func viewWillAppear(_ animated: Bool) {
        fetchFav()
    }
    
    func initiateCollection(){
        favouriteCollectionVIew.dataSource = self
        favouriteCollectionVIew.delegate = self
    }
    
    func registerCell(){
        let uiNib = UINib(nibName: "FavouriteCollectionViewCell", bundle: nil)
        favouriteCollectionVIew.register(uiNib, forCellWithReuseIdentifier: "FavouriteCollectionViewCell")
    }
    
    func fetchFav(){
        let fetchReq : NSFetchRequest<FavouriteMovie> = FavouriteMovie.fetchRequest()
        favMov = try! CoreDataManager.shared.context.fetch(fetchReq)
        favouriteCollectionVIew.reloadData()
    }
}

extension FavouriteViewController : UICollectionViewDataSource{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return favMov.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = favouriteCollectionVIew.dequeueReusableCell(withReuseIdentifier: "FavouriteCollectionViewCell", for: indexPath) as! FavouriteCollectionViewCell
        
        let item = favMov[indexPath.item]
        cell.favTitle.text = item.title
        let imageURl = "\(NetworkConstants.imageUrl)\(item.posterPath ?? "")"
        let url = URL(string: imageURl)
        cell.favPoster.kf.setImage(with: url, placeholder: UIImage(named: "bitcode"))
        
        return cell
    }
}

extension FavouriteViewController : UICollectionViewDelegate{
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let fav = favMov[indexPath.item]
        let movie = Movie(id: Int(fav.id),
                          title: fav.title,
                          overview: fav.overview,
                          posterPath: fav.posterPath,
                          voteAverage: fav.voteAverage,
                          releaseDate: fav.releaseDate)
        
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "DetailedViewController") as! DetailedViewController
        
        vc.moviesContainer = movie
        
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

extension FavouriteViewController : UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let spacing: CGFloat = 10
        let itemsPerRow: CGFloat = 2
        let totalSpacing = (itemsPerRow - 1) * spacing
        let cellWidth = (collectionView.frame.width - totalSpacing) / itemsPerRow
        return CGSize(width: cellWidth, height: 250.0)
    }
}
