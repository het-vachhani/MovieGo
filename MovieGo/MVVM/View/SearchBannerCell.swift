//
//  SearchBannerCell.swift
//  MovieGo
//
//  Created by Mac on 20/11/25.
//

import UIKit

class SearchBannerCell: UITableViewCell {

    @IBOutlet weak var bannerImg: UIImageView!
    @IBOutlet weak var bannerLbl: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
//        bannerImg.layer.cornerRadius = 10
        bannerImg.contentMode = .scaleAspectFit
        bannerImg.clipsToBounds = true
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
