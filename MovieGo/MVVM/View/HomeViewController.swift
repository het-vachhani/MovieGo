//
//  HomeViewController.swift
//  MovieGo
//
//  Created by Mac on 07/11/25.
//

import UIKit
import Kingfisher

class HomeViewController: UIViewController {

    @IBOutlet weak var moviesCollectionView: UICollectionView!
    
    var viewModel = HomeViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()

        initiateCollectionVIew()
        registerCell()
        fetchAPI()
        bindViewModel()
    }

    func initiateCollectionVIew(){
        moviesCollectionView.dataSource = self
        moviesCollectionView.delegate = self
    }
    
    func registerCell(){
        let uiNib = UINib(nibName: "HomeCollectionViewCell", bundle: nil)
        moviesCollectionView.register(uiNib, forCellWithReuseIdentifier: "HomeCollectionViewCell")
    }
    
    func fetchAPI(){
        viewModel.fetch()
    }
    
    func bindViewModel(){
        viewModel.eventHandler = {[weak self] event in
            switch event{
            case.loading:
                print("loading.....")
            
            case.loaded:
                DispatchQueue.main.async {
                    self?.moviesCollectionView.reloadData()
                }
            
            case.stoppedloading:
                print("stop loading......")
                
            case.error(_):
                print("Error")
            }
        }
    }
}

extension HomeViewController : UICollectionViewDataSource{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return viewModel.movies.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = moviesCollectionView.dequeueReusableCell(withReuseIdentifier: "HomeCollectionViewCell", for: indexPath) as! HomeCollectionViewCell
        
        let content = viewModel.movies[indexPath.item]
        cell.movieTitleLbl.text = content.title
        cell.moviePosterImage.image = UIImage(named: "bitcode")
        let trimmedData = content.posterPath?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let moviePosterImage = URL(string: "\(NetworkConstants.imageUrl)\(trimmedData)")
        cell.moviePosterImage.kf.setImage(with: moviePosterImage, placeholder: UIImage(named: "bitcode"))
        print("Poster Path = ", content.posterPath ?? "nil")
    
        return cell
    }
}

extension HomeViewController : UICollectionViewDelegate{
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let movie = viewModel.movies[indexPath.item]
           
        let vc = storyboard?.instantiateViewController(withIdentifier: "DetailedViewController") as! DetailedViewController
        vc.moviesContainer = movie
        
        self.navigationController?.pushViewController(vc, animated: true)
    }
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offsetY = scrollView.contentOffset.y
        let contentHeight = scrollView.contentSize.height
        let height = scrollView.frame.size.height
        
        if offsetY > contentHeight - height{
            viewModel.fetch()
        }
    }
}

extension HomeViewController : UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let spacing: CGFloat = 10
        let itemsPerRow: CGFloat = 3
        let totalSpacing = (itemsPerRow - 1) * spacing
        let cellWidth = (collectionView.frame.width - totalSpacing) / itemsPerRow
        return CGSize(width: cellWidth, height: cellWidth * 2.6)
    }
}
