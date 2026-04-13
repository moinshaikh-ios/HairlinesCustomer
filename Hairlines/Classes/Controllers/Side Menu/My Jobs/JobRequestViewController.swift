//
//  JobRequestViewController.swift
//  Runnahs_Rider
//
//  Created by Umer mac on 05/06/2018.
//  Copyright © 2018 MobInspire. All rights reserved.
//

import UIKit
import ObjectMapper
import Cosmos
import AWSS3

protocol JobRequestViewControllerDelegate {
    func jobRequestPopUpDidDismiss(data:JobDetail)
}

class JobRequestViewController: UIViewController {

    // MARK:- Variables & Constants
    
    @IBOutlet weak var titleLabel: UILabel!
    
    @IBOutlet weak var bottomSheetView: UIView!
    @IBOutlet weak var bottomSheetHeight: NSLayoutConstraint!
    
    @IBOutlet weak var rejectButton: UIButton!
    @IBOutlet weak var acceptButton: UIButton!
    
    @IBOutlet weak var userContentView: UIView!
    @IBOutlet weak var descriptionTextView: UITextView!
    @IBOutlet weak var subHeadingLabel: UILabel!
    @IBOutlet weak var rateLabel: UILabel!
    @IBOutlet weak var workerNameLabel: UILabel!
    @IBOutlet weak var profileImageView: UIImageView!
    @IBOutlet weak var ratingView: CosmosView!
    
    
    var delegate: JobRequestViewControllerDelegate?
    var dataSource = Mapper<JobDetail>().map(JSON: [:])!
    
    // MARK:- UIViewController Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setUpViewController()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        bottomSheetView.roundCorners(uiViewCorners: .top, radius: 20.0)
    }
    
    // MARK:- UIViewController Helper Methods
    
    func setUpViewController() {
        self.view.layoutIfNeeded()
        
        self.dismissOnTap()
        
        let secturedURL = AWSService().getPreSignedURL(S3DownloadKeyName: dataSource.profileImage.replacingOccurrences(of: kS3Prefix, with: ""))
        
        if let url = URL(string: secturedURL) {
            self.profileImageView.af_setImage(withURL: url)
        }
        
        
        workerNameLabel.text = dataSource.name
        ratingView.settings.fillMode = .precise
        ratingView.rating = Double(dataSource.avgRating)
        rateLabel.text = "\(dataSource.avgRating)"
        
        if dataSource.spJobStatus == 10 {
        titleLabel.text = "Appointment Timed Out"
           descriptionTextView.text = "\(dataSource.name) is not available at your specified appointment time! Kindly reassign this appointment to a new Pro."
            
        } else if dataSource.spJobStatus == 9 {
            titleLabel.text = "Appointment Cancelled"
            descriptionTextView.text = "\(dataSource.name) is not available at your specified appointment time! Kindly reassign this appointment to a new Pro."
        }
        
        else if dataSource.spJobStatus == 8 {
            titleLabel.text = "Appointment Rejected"
            descriptionTextView.text = "\(dataSource.name) is not available at your specified appointment time! Kindly reassign this appointment to a new Pro."
        }
        
    }
    
    // MARK:- IBActions
    
    @IBAction func acceptButtonTapped(_ sender: Any) {
        self.dismiss(animated: true) {
            self.delegate?.jobRequestPopUpDidDismiss(data: self.dataSource)
        }
        
    }
    
    @IBAction func rejectButtonTapped(_ sender: Any) {
       
        Utility.showAlertWithCancel(title: "Alert", message: "Are you sure you want to Delete?", actionTitle: "Yes", controller: self) { (alertAction) in
            Utility.showLoading(viewController: self)
            APIClient.shared.deleteJob(jobId: self.dataSource.jobId, { (result, error) in
                Utility.hideLoading(viewController: self)
                if(result != nil){
                    self.dismiss(animated: true, completion: nil)
                }
            })
          
        }
    }
    
}
