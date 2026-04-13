//
//  CategoryCollectionViewCell.swift
//  Runnahs
//
//  Created by Zeeshan@MobInspire on 11/05/2018.
//  Copyright © 2018 MobInspire. All rights reserved.
//

import UIKit

class CategoryCollectionViewCell: UICollectionViewCell {
    
    // MARK: - IBOutlets and variables
    
    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var categoryImageView: UIImageView!
    @IBOutlet weak var categoryLabel: UILabel!
    @IBOutlet weak var categorySubTitleLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        categoryImageView.layer.masksToBounds = true
        categoryImageView.clipsToBounds = true
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        cardView.layer.applyShadow()
    }
    
    class func cellForCollectionView(collectionView: UICollectionView, atIndexPath indexPath: IndexPath) -> CategoryCollectionViewCell {
        let kCategoryCollectionViewCellIdentifier = "kCategoryCollectionViewCellIdentifier"
        collectionView.register(UINib(nibName: "CategoryCollectionViewCell", bundle: .main), forCellWithReuseIdentifier: kCategoryCollectionViewCellIdentifier)
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: kCategoryCollectionViewCellIdentifier, for: indexPath) as! CategoryCollectionViewCell
        return cell
    }
}
