//
//  SearchViewController.swift
//  MovieGo
//
//  Created by Mac on 17/11/25.
//

import UIKit
import Kingfisher

class SearchViewController: UIViewController {
    
    @IBOutlet weak var movieSearchBar: UISearchBar!
    @IBOutlet weak var searchTableView: UITableView!
    
    var viewModel = SearchViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        registerSearch()
        initializeCollection()
        registerCell()
        bindData()
        fetchPopularMovies()
    }
    
    func registerSearch(){
        movieSearchBar.delegate = self
    }
    
    func initializeCollection(){
        searchTableView.dataSource = self
        searchTableView.delegate = self
    }
    
    func registerCell(){
        let uiNib = UINib(nibName: "SearchBannerCell", bundle: nil)
        searchTableView.register(uiNib, forCellReuseIdentifier: "SearchBannerCell")
        
        let nib = UINib(nibName: "SearchSectionCell", bundle: nil)
        searchTableView.register(nib, forCellReuseIdentifier: "SearchSectionCell")
    }
    
    func bindData(){
        viewModel.eventHandler = { [weak self] event in
            switch event{
            case.loaded:
                DispatchQueue.main.async {
                    self?.searchTableView.reloadData()
                }
            default:
                break
            }
        }
    }
    
    func fetchPopularMovies(){
        viewModel.fetchPopular()
        viewModel.fetchTrending()
    }
    
    func detailNavigation(movie : Movie){
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "DetailedViewController") as! DetailedViewController
        
        vc.moviesContainer = movie
        
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

extension SearchViewController : UITableViewDataSource{
    func numberOfSections(in tableView: UITableView) -> Int {
        return viewModel.searchedMovie.isEmpty ? 0 : 4
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch indexPath.section{
        case 0 :
            let cell = searchTableView.dequeueReusableCell(withIdentifier: "SearchBannerCell", for: indexPath) as! SearchBannerCell
            
            let movie = viewModel.searchedMovie.first
            cell.bannerLbl.text = movie?.title
            let url = "\(NetworkConstants.imageUrl)\(movie?.posterPath ?? "")"
            let imageUrl = URL(string: url)
            cell.bannerImg.kf.setImage(with: imageUrl, placeholder: UIImage(named: "bitcode"))
            
            return cell
            
        case 1:
            let cell = searchTableView.dequeueReusableCell(withIdentifier: "SearchSectionCell", for: indexPath) as! SearchSectionCell
            
            cell.headingLbl.text = "Similar Movies"
            cell.movies = viewModel.similarMovies
            
            cell.movieImgCollectionView.reloadData()
            
            cell.onMovieTapped = { [weak self] movies in
                self?.detailNavigation(movie: movies)
            }
            
            return cell
            
        case 2:
            let cell = searchTableView.dequeueReusableCell(withIdentifier: "SearchSectionCell", for: indexPath) as! SearchSectionCell
            
            cell.headingLbl.text = "Popular Movies"
            cell.movies = viewModel.popularMovies
            
            cell.movieImgCollectionView.reloadData()
            
            cell.onMovieTapped = { [weak self] movies in
                self?.detailNavigation(movie: movies)
            }
            
            return cell
            
        default:
            let cell = searchTableView.dequeueReusableCell(withIdentifier: "SearchSectionCell", for: indexPath) as! SearchSectionCell
            
            cell.headingLbl.text = "Trending Now"
            cell.movies = viewModel.trendingMovies
            
            cell.movieImgCollectionView.reloadData()
            
            cell.onMovieTapped = { [weak self] movies in
                self?.detailNavigation(movie: movies)
            }
            
            return cell
        }
    }
}

extension SearchViewController : UITableViewDelegate{
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        switch indexPath.section{
        case 0:
            return 420
            
        default:
            return 230
        }
    }
}

extension SearchViewController : UISearchBarDelegate{
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String){
        if searchText.isEmpty{
            viewModel.searchedMovie.removeAll()
            viewModel.similarMovies.removeAll()
            searchTableView.reloadData()
            return
        }
        viewModel.searchMovies(query: searchText)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8){
            if let firstMovie = self.viewModel.searchedMovie.first{
                self.viewModel.fetchSimilar(movieId: firstMovie.id)
            }
        }
    }
}
