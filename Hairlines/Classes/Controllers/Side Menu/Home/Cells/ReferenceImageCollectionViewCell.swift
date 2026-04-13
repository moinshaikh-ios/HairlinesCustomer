//
//  ReferenceImageCollectionViewCell.swift
//  GetTighenUp
//
//  Created by Akbar Khan on 17/02/2020.
//  Copyright © 2020 HareCut. All rights reserved.
//

import UIKit

class ReferenceImageCollectionViewCell: ScalingCarouselCell {
    
    @IBOutlet weak var subServiceImageView : UIImageView!
    var tapReferenceImageHandler: (() -> Void)?
    //var isActive = false
    
    override func layoutSubviews() {
        super.layoutSubviews()
        subServiceImageView.layer.masksToBounds = true
        subServiceImageView.layer.cornerRadius = 12
        subServiceImageView.clipsToBounds = true
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
            subServiceImageView.isUserInteractionEnabled = true
            subServiceImageView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(tapReferenceImage(_:))))
        }

    @objc private func tapReferenceImage(_ sender: UITapGestureRecognizer) {
            tapReferenceImageHandler?()
    }

    class func instanceFromNib() -> ReferenceImageCollectionViewCell {
        return UINib(nibName: "ReferenceImageCollectionViewCell", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! ReferenceImageCollectionViewCell
    }
    
    class func cellForCollectionView(collectionView: UICollectionView, atIndexPath indexPath: IndexPath) -> ReferenceImageCollectionViewCell {
        let kReferenceImageCollectionViewCellIdentifier = "ReferenceImageCollectionViewCell"
        collectionView.register(UINib(nibName: "ReferenceImageCollectionViewCell", bundle: .main), forCellWithReuseIdentifier: kReferenceImageCollectionViewCellIdentifier)
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: kReferenceImageCollectionViewCellIdentifier, for: indexPath) as! ReferenceImageCollectionViewCell
        return cell
    }
    
    
}
