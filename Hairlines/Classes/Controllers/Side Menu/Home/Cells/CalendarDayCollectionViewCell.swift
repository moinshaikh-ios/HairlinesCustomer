//
//  CalendarDayCollectionViewCell.swift
//  GetTighenUp
//
//  Created by Razi Tiwana on 19/12/2019.
//  Copyright © 2019 HareCut. All rights reserved.
//

import UIKit

class CalendarDayCollectionViewCell: UICollectionViewCell {

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    
    class func cellForCollectionView(collectionView: UICollectionView, atIndexPath indexPath: IndexPath) -> CalendarDayCollectionViewCell {
        let kCellIdentifier = "CalendarDayCollectionViewCell"
        collectionView.register(UINib(nibName: "CalendarDayCollectionViewCell", bundle: .main), forCellWithReuseIdentifier: kCellIdentifier)
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: kCellIdentifier, for: indexPath) as! CalendarDayCollectionViewCell
        return cell
    }

}
