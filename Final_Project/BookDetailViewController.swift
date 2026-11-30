//
//  BookDetailViewController.swift
//  Final_Project
//
//  Created by Koonladar yannakonchomchan on 17/11/2569 BE.
//

import UIKit

class BookDetailViewController: UIViewController {
    
    var item: MediaItem?
    
    @IBOutlet weak var coverImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var creatorLabel: UILabel!
    @IBOutlet weak var finishedDateView: UIView!
    @IBOutlet weak var finishedDateLabel: UILabel!
    @IBOutlet weak var ratingView: UIView!
    @IBOutlet weak var pointLabel: UILabel!
    @IBOutlet weak var ratingLabel: UILabel!
    @IBOutlet weak var ratingMaxLabel: UILabel!
    @IBOutlet weak var starView: UIView!
    @IBOutlet var starButtons: [UIButton]!
    @IBOutlet weak var reviewCardView: UIView!
    @IBOutlet weak var reviewCardHeadLabel: UILabel!
    @IBOutlet weak var reviewLabel: UILabel!
    @IBOutlet weak var reviewButton: UIButton!
    @IBOutlet weak var editButton: UIButton!
    @IBOutlet weak var favoriteButton: UIButton!
    @IBOutlet weak var deleteButton: UIButton!
    
    private let darkGreenColor = UIColor(red: 0.10, green: 0.42, blue: 0.05, alpha: 1.0)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupCardStyles()
        displayItem()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
            
        // อัปเดตมุมโค้งที่อิงตามความสูงจริงหลัง Auto Layout คำนวณเสร็จ
        finishedDateView.layer.cornerRadius = finishedDateView.frame.height / 2
        reviewButton.layer.cornerRadius = reviewButton.frame.height / 2
    }
    
    private func setupCardStyles() {
        coverImageView.layer.cornerRadius = 16
        coverImageView.clipsToBounds = true
        coverImageView.backgroundColor = .systemGray6
            
        finishedDateView.clipsToBounds = true
            
        ratingView.layer.cornerRadius = 16
        reviewCardView.layer.cornerRadius = 16
        reviewButton.clipsToBounds = true
        
        editButton.layer.cornerRadius = 12
        editButton.clipsToBounds = true
        editButton.backgroundColor = darkGreenColor
        editButton.tintColor = .white
                
        favoriteButton.layer.cornerRadius = 12
        favoriteButton.clipsToBounds = true
        
        starView.layer.cornerRadius = 16
        
    }
        
    private func displayItem() {
        guard let item = item else { return }

        titleLabel.text = item.title
        creatorLabel.text = item.creator

        if let imageName = item.coverImageName, !imageName.isEmpty {
            coverImageView.image = UIImage(named: imageName)
        } else {
            coverImageView.image = nil
        }

        if item.dateText.isEmpty {
            finishedDateView.isHidden = true
        } else {
            finishedDateView.isHidden = false
            finishedDateLabel.text = item.dateText
        }

        ratingLabel.text = String(format: "%.1f", item.rating)
        let filledStarCount = Int(item.rating.rounded())
        updateStars(rating: filledStarCount)

        let favoriteTitle = item.isFavorite ? " บันทึกอยู่ในรายการโปรดแล้ว" : " บันทึกไปยังรายการโปรด"
        favoriteButton.setTitle(favoriteTitle, for: .normal)
                
        view.layoutIfNeeded()
        finishedDateView.layer.cornerRadius = finishedDateView.frame.height / 2
        reviewButton.layer.cornerRadius = reviewButton.frame.height / 2
    }
        
    private func updateStars(rating: Int) {
        let symbolConfig = UIImage.SymbolConfiguration(pointSize: 18, weight: .semibold)
        let sortedStars = starButtons.sorted { $0.tag < $1.tag }

        for (index, button) in sortedStars.enumerated() {
            button.configuration = nil
            button.transform = .identity

            let symbolName = (index < rating) ? "star.fill" : "star"
            let image = UIImage(systemName: symbolName, withConfiguration: symbolConfig)

            button.setImage(image, for: .normal)
            button.setImage(image, for: .highlighted)
            button.setImage(image, for: .selected)
            button.tintColor = darkGreenColor
        }
    }
    
    @IBAction func editReviewButtonTapped(_ sender: Any) {
    }
    
    
    @IBAction func starButtonTapped(_ sender: Any) {
    }
    
    @IBAction func editRecordButtonTapped(_ sender: Any) {
    }
    
    
    @IBAction func favoriteButtonTapped(_ sender: Any) {
    }
    
    @IBAction func deleteButtonTapped(_ sender: Any) {
    }
    
    
}
