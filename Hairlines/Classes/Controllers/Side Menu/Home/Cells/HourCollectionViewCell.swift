//
//  HourCollectionViewCell.swift
//  TradesMen
//
//  Created by Umer mac on 13/03/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit

class HourCollectionViewCell: UICollectionViewCell {

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    class func cellForCollectionView(collectionView: UICollectionView, atIndexPath indexPath: IndexPath) -> HourCollectionViewCell {
        let kHourCollectionViewCellIdentifier = "kHourCollectionViewCellIdentifier"
        collectionView.register(UINib(nibName: "HourCollectionViewCell", bundle: .main), forCellWithReuseIdentifier: kHourCollectionViewCellIdentifier)
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: kHourCollectionViewCellIdentifier, for: indexPath) as! HourCollectionViewCell
        return cell
    }
    
}
