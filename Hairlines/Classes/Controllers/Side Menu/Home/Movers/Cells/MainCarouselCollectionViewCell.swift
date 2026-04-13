//
//  MainCarouselCollectionViewCell.swift
//  GetTighenUp
//
//  Created by Razi Tiwana on 12/12/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit

class MainCarouselCollectionViewCell: ScalingCarouselCell {

    @IBOutlet weak var serviceTitleLabel : UILabel!
    @IBOutlet weak var serviceDetailLabel : UILabel!
    @IBOutlet weak var cardView: UIView!
    
    var isActive = false
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        //mainView.roundCorners(uiViewCorners: .bottom, radius: 6)
        cardView.applyGradient(withColours: [#colorLiteral(red: 0.3137254902, green: 0.3607843137, blue: 0.6078431373, alpha: 1) , UIColor.buttonPrimary()], gradientOrientation: .horizontal)
         
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        
        
    }
    
    class func cellForCollectionView(collectionView: UICollectionView, atIndexPath indexPath: IndexPath) -> MainCarouselCollectionViewCell {
        let kDocumentShowCollectionViewCellIdentifier = "MainCarouselCollectionViewCell"
        collectionView.register(UINib(nibName: "MainCarouselCollectionViewCell", bundle: .main), forCellWithReuseIdentifier: kDocumentShowCollectionViewCellIdentifier)
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: kDocumentShowCollectionViewCellIdentifier, for: indexPath) as! MainCarouselCollectionViewCell
        return cell
    }
    
}
