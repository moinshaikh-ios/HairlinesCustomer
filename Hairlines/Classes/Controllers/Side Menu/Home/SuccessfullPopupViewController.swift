//
//  SuccessfullPopupViewController.swift
//  Boon4
//
//  Created by Huzaifa on 9/19/18.
//  Copyright © 2018 UmairAFzal. All rights reserved.
//

import UIKit

protocol SuccessfullPopupViewControllerDelegate {
    func didTappedContinueButton(viewController: SuccessfullPopupViewController)
}

class SuccessfullPopupViewController: UIViewController {

    // MARK: - IBOutlets & Variables
    
    @IBOutlet weak var alertImageView: UIImageView!
    @IBOutlet weak var backgroundView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var detailLabel: UILabel!
    @IBOutlet weak var continueButton: GetTightButton!
    
    var delegate: SuccessfullPopupViewControllerDelegate?
    var isFromPackageSummery = false
    var isPaymentFailed = false
    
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
        
    }
    
    func setupNavigationControllerUI() {
        
    }
    
    // MARK: - Selectors
    
    // MARK: - IBActions
    
    @IBAction func continueButtonTapped(_ sender: Any) {
        self.dismiss(animated: true) {
           self.delegate?.didTappedContinueButton(viewController: self)
        }
        
        
    }
    
    // MARK: - Private Methods

}
extension SuccessfullPopupViewController: ApplicationMainDelegate {
    func didBecomeActive() {
        
    }
    
    func didReceiveNewMessageEvent(message: Message) {
        
    }
    
    func didRecieveSpOfferAcceptedEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpOfferRejectedEvent(data: UserPushNotitfication) {
        
        self.dismiss(animated: true) {
            Utility.setupHomeViewController()
        }
        
    }
    
    func didRecievejobTimeOutEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpOnWayEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpArrivedEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpStartJobEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpCompleteJobEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpCancelJobEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpResumeJobEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpPauseJobEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpLocationTrackingEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpAddLineItemEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpDeleteLineItemEvent(data: UserPushNotitfication) {
        
    }
    func didRecieveSpUpdateLineItemEvent(data: UserPushNotitfication) {
        
    }
    func didRecieveSpConsultServiceEvent(data: UserPushNotitfication) {
    
    }
    
    func didRecieveAdminCompleteJobEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveNotificationFromAdminEvent(data: UserPushNotitfication) {
        
    }
    
    
}
