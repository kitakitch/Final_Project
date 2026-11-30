//
//  FavoriteCollectionViewCell.swift
//  Final_Project
//
//  Created by Koonladar yannakonchomchan on 17/11/2569 BE.
//

import UIKit

class FavoriteCollectionViewCell: UICollectionViewCell {
    
    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var coverImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var creatorLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var favoriteButton: UIButton!
    @IBOutlet weak var categoryBadgeView: UIView!
    @IBOutlet weak var categoryLabel: UILabel!
    @IBOutlet weak var statusBarView: UIView!
    @IBOutlet weak var ratingLabel: UILabel!
    @IBOutlet weak var statusLabel: UILabel!
    
    @IBAction func favoriteButtonTapped(_ sender: Any) {
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
            
        cardView.layer.cornerRadius = 16
        cardView.layer.masksToBounds = true
                
        coverImageView.layer.cornerRadius = 12
        coverImageView.layer.masksToBounds = true
                
        categoryBadgeView.layer.cornerRadius = categoryBadgeView.frame.height / 2
        categoryBadgeView.layer.masksToBounds = true
                
        statusBarView.layer.cornerRadius = statusBarView.frame.height / 2
        statusBarView.layer.masksToBounds = true
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        configureCardAppearance()
    }

    private func configureCardAppearance() {
            
        cardView.layer.cornerRadius = 16
        cardView.layer.masksToBounds = true
            
        coverImageView.layer.cornerRadius = 12
        coverImageView.layer.masksToBounds = true
        coverImageView.contentMode = .scaleAspectFill
    }
    

    
//        @IBOutlet weak var posterImageView: UIImageView!
//        @IBOutlet weak var categoryBadgeLabel: UILabel!
//        @IBOutlet weak var titleLabel: UILabel!
//        @IBOutlet weak var ratingLabel: UILabel!
//        
//        override func awakeFromNib() {
//            super.awakeFromNib()
//            posterImageView.layer.cornerRadius = 12
//            posterImageView.clipsToBounds = true
//            
//            categoryBadgeLabel.layer.cornerRadius = 6
//            categoryBadgeLabel.clipsToBounds = true
//        }
        
//        func configure(with item: ProfileViewController.FavoriteItem) {
//            titleLabel.text = item.title
//            categoryBadgeLabel.text = " \(item.category) "
//            ratingLabel.text = "★ \(item.rating)"
//            
//            // โหลดรูปจาก Assets (หากยังไม่มีรูปให้ใส่สีพื้นหลังสำรองไว้)
//            if let image = UIImage(named: item.posterImageName) {
//                posterImageView.image = image
//            } else {
//                posterImageView.backgroundColor = .systemGray4
//            }
//        }
    }
