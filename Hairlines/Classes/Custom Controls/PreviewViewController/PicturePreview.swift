//
//  PicturePreview.swift
//  Shoclef – Shop Live. Worldwide
//
//  Created by Nomi Malik on 08/03/2019.
//  Copyright © 2019 Nomi Malik. All rights reserved.
//

import UIKit
import Lightbox
import AVKit

class PicturePreview: NSObject,LightboxControllerPageDelegate,LightboxControllerDismissalDelegate {
    
    
   static let shared = PicturePreview()
    private override init() {
    }
    
    public func showImagePreview(_ images: [UIImage]) -> LightboxController{
        // Create an instance of LightboxController.
        var lightBoxImg = [LightboxImage]()
        for i in 0..<images.count{
            lightBoxImg.append(LightboxImage(image: images[i]))
        }
        
        LightboxConfig.CloseButton.text = "⨯"
        let controller = LightboxController(images: lightBoxImg)
        
        // Set delegates.
        controller.pageDelegate = self
        controller.dismissalDelegate = self
        controller.dynamicBackground = true
        
        return controller
    }
    public func showImagePreviewWithURL(_ images: [URL?]) -> LightboxController{
        // Create an instance of LightboxController.
        var lightBoxImg = [LightboxImage]()
        for i in 0..<images.count{
            lightBoxImg.append(LightboxImage(imageURL: images[i]!))
        }
        
        LightboxConfig.CloseButton.text = "⨯"
        let controller = LightboxController(images: lightBoxImg)
        
        // Set delegates.
        controller.pageDelegate = self
        controller.dismissalDelegate = self
        controller.dynamicBackground = true
        
        return controller
    }
    public func playVideo(_ thumbNail:[URL?],_ videoURl: [URL?]) -> LightboxController{
        var lightBoxImg = [LightboxImage]()
        for i in 0..<videoURl.count{
            lightBoxImg.append(LightboxImage(imageURL: thumbNail[i]!, text: "", videoURL: videoURl[i]!))
        }
        LightboxConfig.CloseButton.text = "⨯"
        LightboxConfig.handleVideo = { from, videoURL in
            // Custom video handling
            let videoController = AVPlayerViewController()
            videoController.player = AVPlayer(url: videoURL)
            
            from.present(videoController, animated: true) {
                videoController.player?.play()
            }
        }
        let controller = LightboxController(images: lightBoxImg)
        
        // Set delegates.
        controller.pageDelegate = self
        controller.dismissalDelegate = self
        controller.dynamicBackground = true
        
        return controller
    }
    func lightboxControllerWillDismiss(_ controller: LightboxController) {
        
    }
    
    func lightboxController(_ controller: LightboxController, didMoveToPage page: Int) {
        
    }
}
