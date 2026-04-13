//
//  UserJobDateSelectorCollectionViewCell.swift
//  MovebigUser
//
//  Created by Zeshan Ahmad on 27/02/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit

class UserJobDateSelectorCollectionViewCell: UICollectionViewCell {
    @IBOutlet weak var dayNameLabel: UILabel!
    @IBOutlet weak var dayLabel: UILabel!
    @IBOutlet weak var monthLabel: UILabel!
    @IBOutlet weak var circleImageView: UIImageView!
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override var isSelected: Bool{
        didSet{
            if self.isSelected
            {
                self.transform = CGAffineTransform(scaleX: 1.3, y: 1.3)
                circleImageView.isHidden = false
                monthLabel.isHidden = false
                dayNameLabel.isHidden = false
                dayLabel.textColor = UIColor.buttonPrimary()
                
            }
            else
            {
                self.transform = CGAffineTransform.identity
                circleImageView.isHidden = true
                monthLabel.isHidden = true
                dayNameLabel.isHidden = true
                dayLabel.textColor = UIColor.darkGray
            }
        }
    }
    
    class func cellForCollectionView(collectionView: UICollectionView, atIndexPath indexPath: IndexPath) -> UserJobDateSelectorCollectionViewCell {
        let kDocumentShowCollectionViewCellIdentifier = "kUserJobDateSelectorCollectionViewCellIdentifier"
        collectionView.register(UINib(nibName: "UserJobDateSelectorCollectionViewCell", bundle: .main), forCellWithReuseIdentifier: kDocumentShowCollectionViewCellIdentifier)
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: kDocumentShowCollectionViewCellIdentifier, for: indexPath) as! UserJobDateSelectorCollectionViewCell
        return cell
    }
}
