//
//  ContactSupportViewController.swift
//  Hairlines
//
//  Created by Akbar Khan on 29/09/2020.
//  Copyright © 2020 HareCut. All rights reserved.
//

import UIKit
import ObjectMapper
import MessageUI

class ContactSupportViewController: UIViewController {

    
    @IBOutlet weak var contactSupporterImage: UIImageView!
    
    @IBOutlet weak var callSupportTeamButton: UIButton!
    
    @IBOutlet weak var messageTextView: VTUITextView!
    @IBOutlet weak var sendMessageButton: UIButton!
    
    
    @IBOutlet weak var followUsOnFacebookButton: UIButton!
    
    @IBOutlet weak var followUsOnTwitterButton: UIButton!
    
    @IBOutlet weak var followUsOnInstaButton: UIButton!
    
    @IBOutlet weak var textCountLabel: UILabel!
    
    var isFromSideMenu = false
    var adminPhoneNumber = ""
    var adminEmail = ""
    var facebookLink = ""
    var instagramLink = ""
    var twitterLink = ""
    var availabilityTime = ""
    
    // MARK:- ViewControllers Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        messageTextView.textViewDelegate = self
        messageTextView.isLimitApplicable = true
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.messageTextView.text = ""
        textCountLabel.text = "\(messageTextView.text.count)/200"
        ///setupLargeNavigationbar(title: "Contact Support", detail: "", icon: nil)
        setUPNavigationbar(title: "Contact Support".localized, detail: "", viewController: self)
        
        loadData()
    }
    
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        setUpViewController()
    }
    
    // MARK:- Helper Methods
    
    func setUpViewController() {
    }
    func loadData() {
        Utility.showLoading(viewController: self)
        APIClient.shared.getContactInfo { result, error in
            Utility.hideLoading(viewController: self)
            if error == nil {
                
                let dataDic = result as? [String:Any]
                self.adminPhoneNumber = (dataDic?["adminPhoneNumber"] as? String) ?? ""
                self.adminEmail = (dataDic?["adminEmail"] as? String) ?? ""
                self.facebookLink = (dataDic?["facebookLink"] as? String) ?? ""
                self.instagramLink = (dataDic?["instagramLink"] as? String) ?? ""
                self.twitterLink = (dataDic?["twitterLink"] as? String) ?? ""
                self.availabilityTime = (dataDic?["availabilityTime"] as? String) ?? ""
                
            }
        }
    }
    
    
    func isValidInput() -> Bool {
        if messageTextView.text.isEmpty {
            NSError.showErrorWithMessage(message: "Please enter your message!".localized, viewController: self)
            return false
        }
        return true
    }
    
    
    @IBAction func callSupportTeamButtonTapped(_ sender: Any) {
        
//        let dialer = URL(string: "tel://\(self.adminPhoneNumber)")
//        if let dialerURL = dialer {
//            UIApplication.shared.open(dialerURL)
//        }
        self.adminPhoneNumber = self.adminPhoneNumber.replacingOccurrences(of: " ", with: "")
        self.adminPhoneNumber = self.adminPhoneNumber.replacingOccurrences(of: "(", with: "")
        self.adminPhoneNumber = self.adminPhoneNumber.replacingOccurrences(of: ")", with: "")
        Utility.openDialerWith(number: self.adminPhoneNumber)
    }
    
    @IBAction func sendMessageButtonTapped(_ sender: Any) {
        
        if !isValidInput() {
            return
        }
        
        if !MFMailComposeViewController.canSendMail() {
            print("Mail services are not available")
            return
        }
        
        let email = [self.adminEmail]
        let subject = "Hairlines"
        let bodyText = messageTextView.text!
        
        let composeVC = MFMailComposeViewController()
        composeVC.mailComposeDelegate = self
         
        // Configure the fields of the interface.
        composeVC.setToRecipients(email)
        composeVC.setSubject(subject)
        composeVC.setMessageBody(bodyText, isHTML: false)
         
        // Present the view controller modally.
        self.present(composeVC, animated: true, completion: nil)
        
        /*
        if !isValidInput() {
            return
        }
        
        Utility.showLoading(viewController: self)
        
        APIClient.shared.sendMessageToContactSupporter(message: messageTextView.text) { (result, error) in
            
            Utility.hideLoading(viewController: self)
            
            if error != nil {
                error?.showErrorBelowNavigation(viewController: self)
                
            } else {
                
                if let data = Mapper<Account>().map(JSONObject: result) {
                    
                }
                
            }
        }
        */
    }
    
    @IBAction func followUsOnFacebookButtonTapped(_ sender: Any) {
        
        let facebookURL = URL(string: self.facebookLink)
        
        if let facebookURL = facebookURL {
            if UIApplication.shared.canOpenURL(facebookURL) {
                UIApplication.shared.open(facebookURL)
            } else {
                if let url = URL(string: "http://facebook.com") {
                    UIApplication.shared.open(url)
                }
            }
        }
        
    }
    @IBAction func followUsOnTwitterButtonTapped(_ sender: Any) {
        
        //let screenName =  "Hairlines"
        let appURL = URL(string: self.twitterLink)!
        let webURL = URL(string: self.twitterLink)!

        if UIApplication.shared.canOpenURL(appURL) {
             UIApplication.shared.open(appURL)
        } else {
            UIApplication.shared.open(webURL)
        }
        
    }
    
    @IBAction func followUsOnInstaButtonTapped(_ sender: Any) {
        
        //let screenName =  "Hairlines"
        let appURL = URL(string: self.instagramLink)!
        let webURL = URL(string: self.instagramLink)!

        if UIApplication.shared.canOpenURL(appURL) {
             UIApplication.shared.open(appURL)
        } else {
            UIApplication.shared.open(webURL)
        }
        
    }
}

extension ContactSupportViewController: VTUITextViewDelegate {
    
    func textDidChange(textView: VTUITextView) {
        textCountLabel.text = "\(messageTextView.text.count)/200"
    }
    
}

extension ContactSupportViewController: MFMailComposeViewControllerDelegate {
    
    func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: Error?) {
        
        switch result {
        case .cancelled:
            print("Mail cancelled")
        case .saved:
            print("Mail saved")
        case .sent:
            print("Mail sent")
        case .failed:
            print("Mail sent failure: \(String(describing: error?.localizedDescription))")
        default:
            break
        }
        dismiss(animated: true, completion: nil)

        
    }
    
}
