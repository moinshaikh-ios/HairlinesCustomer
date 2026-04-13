//
//  JobAcceptedPopupViewController.swift
//  GetTighenUp
//
//  Created by Razi Tiwana on 16/12/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit
import Cosmos
import ObjectMapper
import SlideMenuControllerSwift

class JobAcceptedPopupViewController: UIViewController {

    @IBOutlet weak var backgroundView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var detailLabel: UILabel!
    @IBOutlet weak var continueButton: GetTightButton!
    
    @IBOutlet weak var profileImageView: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var ratingView: CosmosView!
    @IBOutlet weak var ratingLabel: UILabel!
    
    var dataSource = Mapper<JobDetail>().map(JSONObject: [:])!
    
    var message = ""
    
    // MARK: - UIViewController Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupViewControllerUI()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        backgroundView.roundCorners(uiViewCorners: .top, radius: 2.0)
    }
    
    // MARK:- UIViewController Helper Methods
    
    func setupViewControllerUI() {
        detailLabel.text = message
        
        ratingLabel.text = String(dataSource.avgRating)
        ratingView.settings.fillMode = .precise
        ratingView.rating = Double(dataSource.avgRating)
        nameLabel.text = dataSource.name
        
        let secturedURL = AWSService().getPreSignedURL(S3DownloadKeyName: dataSource.profileImage.replacingOccurrences(of: kS3Prefix, with: ""))
        
        if let url = URL(string: secturedURL) {
            profileImageView.af_setImage(withURL: url)
        }
    }
    
    func setupNavigationControllerUI() {
        
    }
    
    // MARK: - Selectors
    
    // MARK: - IBActions
    
    @IBAction func continueButtonTapped(_ sender: Any) {
        self.dismiss(animated: true) {
            if let rootVC = UIApplication.shared.keyWindow?.rootViewController {
                
                if rootVC.isKind(of: SlideMenuController.self) {
                    ((rootVC as! SlideMenuController).leftViewController as! SideMenuViewController).changeViewController(LoggedInLeftMenu.myJobs)
                }
            }
        }
        
    }
    
    // MARK: - Private Methods
    
}
