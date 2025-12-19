//
//  File.swift
//  MovieGo
//
//  Created by Mac on 07/11/25.
//
import UIKit
import CoreData

final class CoreDataManager{
    static let shared = CoreDataManager()
    
    private init() {}
    
    let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
    
    func save(){
        do{
            try context.save()
        }catch{
            print("Error")
        }
    }
    
    func addFav(movie : Movie){
        let fav = FavouriteMovie(context: context)
        
        fav.id = Int64(movie.id)
        fav.title = movie.title
        fav.overview = movie.overview
        fav.posterPath = movie.posterPath
        fav.releaseDate = movie.releaseDate
        fav.voteAverage = movie.voteAverage!
        save()
    }
    
    func removeFav(id : Int){
        let req : NSFetchRequest<FavouriteMovie> = FavouriteMovie.fetchRequest()
        req.predicate = NSPredicate(format: "id == %d", id)
        
        let result = try! context.fetch(req).first
        context.delete(result!)
        save()
    }
    
    func isFav(id : Int) -> Bool{
        let request : NSFetchRequest<FavouriteMovie> = FavouriteMovie.fetchRequest()
        request.predicate = NSPredicate(format: "id ==%d", id)
        
        let count = try! context.count(for: request)
        return count > 0 
    }
}
