//
//  UIImageView.swift
//  Boon4
//
//  Created by Umer mac on 05/12/2018.
//  Copyright © 2018 UmairAFzal. All rights reserved.
//

import Foundation
import UIKit
import AlamofireImage

extension UIImageView {
    
    func setupActivityIndicator() {
        
        let activityIndicator = UIActivityIndicatorView(frame: CGRect(x: (frame.size.width/2) - 15, y: (frame.size.height/2) - 15, width: 30, height: 30))
        activityIndicator.tag = 6565
        activityIndicator.startAnimating()
        activityIndicator.color = UIColor.navigationTitle()
        self.addSubview(activityIndicator)
        self.bringSubviewToFront(activityIndicator)
    }
    
    func stopActivityIndicator() {
        if let activityInficator = self.viewWithTag(6565) {
            activityInficator.removeFromSuperview()
        }
    }
    
    func setImage(withUrl url: URL, andPlaceholder placeholder: UIImage?) {
        self.layoutIfNeeded()
        self.setupActivityIndicator()
        let filter = self.frame.size.width == 0 || self.frame.size.height == 0 ? nil : AspectScaledToFillSizeFilter(size: self.frame.size)
        
        self.af_setImage(withURL: url, placeholderImage: nil, filter: filter, progress: nil, progressQueue: DispatchQueue.main, imageTransition: ImageTransition.crossDissolve(0.5), runImageTransitionIfCached: false) { (image) in
            self.stopActivityIndicator()
        }
    }
    
    func setImage(inTableCell cell: UITableViewCell, withUrl url: URL, placeholder: UIImage?, customCenterX: Double = -1.0) {
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.layoutIfNeeded()
            cell.layoutIfNeeded()
            
            //            if customCenterX != -1.0 {
            //                let center = CGPoint(x: customCenterX, y: Double(self.frame.midY))
            //                cell.setupActivityIndicator(center: center)
            //
            //            } else {
            //                cell.setupActivityIndicator(center: self.center)
            //            }
            
            self.setupActivityIndicator()
            let filter = self.frame.size.width == 0 || self.frame.size.height == 0 ? nil : AspectScaledToFillSizeFilter(size: self.frame.size)
            
            self.af_setImage(withURL: url, placeholderImage: nil, filter: filter, progress: nil, progressQueue: DispatchQueue.main, imageTransition: ImageTransition.crossDissolve(0.5), runImageTransitionIfCached: false) { (image) in
                self.stopActivityIndicator()
            }
        }
    }
    
    func setImage(inCollectionCell cell: UICollectionViewCell, withUrl url: URL, placeholder: UIImage?) {
        cell.layoutIfNeeded()
        self.layoutIfNeeded()
        self.setupActivityIndicator()
        
        //let filter = AspectScaledToFillSizeFilter(size: self.frame.size)
        
        af_setImage(withURL: url, placeholderImage: nil, filter: nil, progress: nil, progressQueue: DispatchQueue.main, imageTransition: ImageTransition.crossDissolve(0.5), runImageTransitionIfCached: false) { (image) in
            self.stopActivityIndicator()
        }
    }
}
