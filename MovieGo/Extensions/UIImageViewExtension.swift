//
//  UIImageViewExtension.swift
//  MovieGo
//
//  Created by Mac on 10/11/25.
//
import UIKit

extension UIImageView{
    func setImage(from posterPath: String?){
        let baseURL = "https://image.tmdb.org/t/p/w500"
        let url = URL(string: baseURL + (posterPath ?? ""))
        
        DispatchQueue.global().async {
            let data = try? Data(contentsOf: url!)
            let image = UIImage(data: data!)
            DispatchQueue.main.async {
                self.image = image
            }
        }
    }
}
