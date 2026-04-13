//
//  ReferenceImageTableViewCell.swift
//  GetTighenUp
//
//  Created by Akbar Khan on 17/02/2020.
//  Copyright © 2020 HareCut. All rights reserved.
//

import UIKit
import AWSS3

class ReferenceImageTableViewCell: UITableViewCell {

    @IBOutlet weak var collectionView : ScalingCarouselView!
    @IBOutlet weak var referenceImagesDescLabel : UILabel!
    @IBOutlet weak var referenceViewHeightConstraint: NSLayoutConstraint!
        var referenceImages = [String]()
        //var isActive = false
        
        override func awakeFromNib() {
            super.awakeFromNib()
            // Initialization code
            
            collectionView.delegate = self
            collectionView.dataSource = self
            
//            if referenceImages.count == 0 {
//                referenceImagesDescLabel.text = "There is No reference Images"
//                referenceViewHeightConstraint.constant = 0.0
//            }
            
        }

        class func instanceFromNib() -> ReferenceImageTableViewCell {
            return UINib(nibName: "ReferenceImageTableViewCell", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! ReferenceImageTableViewCell
        }
        
        class func cellForTableView(tableView: UITableView, atIndexPath indexPath: IndexPath) -> ReferenceImageTableViewCell {
            let kReferenceImageTableViewCellIdentifier = "kReferenceImageTableViewCelldentifier"
            tableView.register(UINib(nibName: "ReferenceImageTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kReferenceImageTableViewCellIdentifier)
            
            let cell = tableView.dequeueReusableCell(withIdentifier: kReferenceImageTableViewCellIdentifier, for: indexPath) as! ReferenceImageTableViewCell
            
            return cell
        }
        
    }



extension ReferenceImageTableViewCell : UICollectionViewDelegate , UICollectionViewDataSource , UICollectionViewDelegateFlowLayout {
    
    //MARK: - CollectionViewDelegate and DataSource
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return referenceImages.count > 0 ? referenceImages.count : 0
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell = ReferenceImageCollectionViewCell.cellForCollectionView(collectionView: collectionView, atIndexPath: indexPath)
        //let subService = service.subServices[indexPath.item]
        //cell.serviceTitleLabel.text = subService.serviceName
        
        
        let secturedURL = AWSService().getPreSignedURL(S3DownloadKeyName: referenceImages[indexPath.row].replacingOccurrences(of: kS3Prefix, with: ""))
        
        if let url = URL(string: secturedURL) {
            cell.subServiceImageView.setImage(inCollectionCell: cell, withUrl: url, placeholder: #imageLiteral(resourceName: "img_placeholder"))
        }
        
        
        /*
        let selectedItem = referenceImages[indexPath.row]
        //MARK: tap on the image.
        cell.tapReferenceImageHandler = {[weak self] () in
            var images = [URL]()
            for i in 0..<self!.referenceImages.count {
                if let imgURL = self?.referenceImages[i] {
                    
                    let secturedURL = AWSService().getPreSignedURL(S3DownloadKeyName: imgURL.replacingOccurrences(of: kS3Prefix, with: ""))
                    
                    images.append(URL(string: secturedURL.removeSpace())!)
                }
            }
            
            UIApplication.getTopMostViewController()?.present(PicturePreview.shared.showImagePreviewWithURL(images), animated: true, completion: nil)
            
        }
        */
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        
        return 0
    }
    /*
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        
        //if scrollView != tableView {
        guard let index = collectionView.currentCenterCellIndex else { return  }
        currentSubService = index.item
        updateText()
        //}
    }
    */
}
