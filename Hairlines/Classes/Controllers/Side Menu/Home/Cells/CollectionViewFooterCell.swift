//
//  CollectionViewFooterCell.swift
//  Runnahs
//
//  Created by Zeeshan@MobInspire on 25/06/2018.
//  Copyright © 2018 MobInspire. All rights reserved.
//

import UIKit
import NVActivityIndicatorView

class CollectionViewFooterCell: UICollectionViewCell {

    @IBOutlet weak var activityView: NVActivityIndicatorView!
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        activityView.type = .ballClipRotate
        activityView.color = UIColor.buttonPrimary()
        activityView.startAnimating()
    }
    
    class func cellForCollectionViewFooter(collectionView: UICollectionView, atIndexPath indexPath: IndexPath) -> UICollectionReusableView {
        let kCollectionViewFooterCellIdentifier = "kCategoryCollectionViewCellIdentifier"
        collectionView.register(UINib(nibName: "CollectionViewFooterCell", bundle: .main), forSupplementaryViewOfKind: UICollectionView.elementKindSectionFooter, withReuseIdentifier: kCollectionViewFooterCellIdentifier)
        let cell = collectionView.dequeueReusableSupplementaryView(ofKind: UICollectionView.elementKindSectionFooter, withReuseIdentifier: kCollectionViewFooterCellIdentifier, for: indexPath)
        return cell
    }
}
