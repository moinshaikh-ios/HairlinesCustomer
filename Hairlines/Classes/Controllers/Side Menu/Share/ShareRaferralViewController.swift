//
//  ShareRaferralViewController.swift
//  Boon4
//
//  Created by Mac on 19/09/2018.
//  Copyright © 2018 UmairAFzal. All rights reserved.
//

import UIKit
import ObjectMapper

class ShareRaferralViewController: UIViewController {

    // MARK: - Variables & Constants
    
    @IBOutlet weak var referralView: UIView!
    @IBOutlet weak var refferalAmountLabel: UILabel!
    @IBOutlet weak var copyButton: UIButton!
    @IBOutlet weak var referalCodeTextField: Boon4TextField!
    @IBOutlet weak var shareButton: UIButton!
    @IBOutlet weak var useCreditFirstSwitch: UISwitch!
    
    var dataSource = Mapper<Share>().map(JSON: [:])!
    
    // MARK: - UIViewController Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        ///setupLargeNavigationbar(title: "Share & Get Discount", detail: "", icon: nil)
        setUPNavigationbar(title: "Share & Get Discount".localized, detail: "", viewController: self)
        loadData()
    }
    

    // MARK: - IBActions
    
    @IBAction func shareButtonTapped(_ sender: Any) {
        
        let message = "Share app using referal code %@ to get discount."
        
        let shareMessage = String(format:message, referalCodeTextField.text!)
        let string = "\(shareMessage)\niOS :- \(kiOSUserAppUrl)\nAndroid :- \(kAndroidUserAppUrl)"
        //let string = "\(shareMessage)\n\(kUserAppUrl)"
        let activityItems: [Any] = ["",string]
        let activityController = UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
        
        present(activityController, animated: true, completion: nil)
    }
    
    @IBAction func copyButtonTapped(_ sender: Any) { 
        UIPasteboard.general.string = referalCodeTextField.text!
        NSError.showErrorWithMessage(message: "Code has been copied !", viewController: self, type: .success)
    }
    
    @IBAction func creditFirstTapped(_ sender: UISwitch) {
        
        dataSource.updateUseCreditfirst(viewController: self) { (result, error) in
            
            if error == nil {
                
                
            } else {
                sender.isOn = !sender.isOn
            }
        }
    }
    
    // MARK:- Private Methods
    
    func loadData() {
        dataSource.getReferralCode(viewController: self) { [weak self] (result, error) in
            guard let self = self else { return }
            
            if error == nil {
                self.referalCodeTextField.text = result.refferCode
                self.refferalAmountLabel.text = result.referralEarning.stringFormate()
                self.useCreditFirstSwitch.isOn = result.useCreditFirst
            }
        }
    }
}
