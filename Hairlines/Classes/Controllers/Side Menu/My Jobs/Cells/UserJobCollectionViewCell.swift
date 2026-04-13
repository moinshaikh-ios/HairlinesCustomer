//
//  UserJobCollectionViewCell.swift
//  MovebigUser
//
//  Created by Zeshan Ahmad on 27/02/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit

class UserJobCollectionViewCell: UICollectionViewCell {
    @IBOutlet weak var cellCircleView: UIView!
    @IBOutlet weak var valueLabel: UILabel!
    
    override var isSelected: Bool {
        didSet {
            
            if self.isSelected {
                self.cellCircleView.backgroundColor = UIColor.buttonPrimary()
                self.valueLabel.textColor = .white
                
            } else {
                //115 117 132
                self.cellCircleView.backgroundColor = .white
                self.valueLabel.textColor = UIColor.navigationTitle()
            }
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    
    class func cellForCollectionView(collectionView: UICollectionView, atIndexPath indexPath: IndexPath) -> UserJobCollectionViewCell {
        let kDocumentShowCollectionViewCellIdentifier = "kUserJobCollectionViewCellIdentifier"
        collectionView.register(UINib(nibName: "UserJobCollectionViewCell", bundle: .main), forCellWithReuseIdentifier: kDocumentShowCollectionViewCellIdentifier)
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: kDocumentShowCollectionViewCellIdentifier, for: indexPath) as! UserJobCollectionViewCell
        return cell
    }
}
