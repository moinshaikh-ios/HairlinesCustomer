//
//  MinutesCollectionViewCell.swift
//  TradesMen
//
//  Created by Umer mac on 13/03/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit

class MinutesCollectionViewCell: UICollectionViewCell {

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    class func cellForCollectionView(collectionView: UICollectionView, atIndexPath indexPath: IndexPath) -> MinutesCollectionViewCell {
        let kMinutesCollectionViewCellIdentifier = "kMinutesCollectionViewCellIdentifier"
        collectionView.register(UINib(nibName: "MinutesCollectionViewCell", bundle: .main), forCellWithReuseIdentifier: kMinutesCollectionViewCellIdentifier)
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: kMinutesCollectionViewCellIdentifier, for: indexPath) as! MinutesCollectionViewCell
        return cell
    }
    
}
