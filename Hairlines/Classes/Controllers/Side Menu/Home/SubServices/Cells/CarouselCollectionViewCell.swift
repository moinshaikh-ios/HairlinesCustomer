//
//  CarouselCollectionViewCell.swift
//  GetTighenUp
//
//  Created by Nemoo on 01/04/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit

class CarouselCollectionViewCell: ScalingCarouselCell {
    
    @IBOutlet weak var subServiceImageView : UIImageView!
    @IBOutlet weak var serviceTitleLabel : UILabel!
    
    var isActive = false
    
    override func layoutSubviews() {
        super.layoutSubviews()
        subServiceImageView.layer.masksToBounds = true
        subServiceImageView.layer.cornerRadius = 10
        subServiceImageView.clipsToBounds = true
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    class func instanceFromNib() -> CarouselCollectionViewCell {
        return UINib(nibName: "CarouselCollectionViewCell", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! CarouselCollectionViewCell
    }
    
    class func cellForCollectionView(collectionView: UICollectionView, atIndexPath indexPath: IndexPath) -> CarouselCollectionViewCell {
        let kDocumentShowCollectionViewCellIdentifier = "CarouselCollectionViewCell"
        collectionView.register(UINib(nibName: "CarouselCollectionViewCell", bundle: .main), forCellWithReuseIdentifier: kDocumentShowCollectionViewCellIdentifier)
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: kDocumentShowCollectionViewCellIdentifier, for: indexPath) as! CarouselCollectionViewCell
        return cell
    }
    
}
