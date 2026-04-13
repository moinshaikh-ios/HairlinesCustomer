//
//  SuccessfullPopupViewController.swift
//  Boon4
//
//  Created by Huzaifa on 9/19/18.
//  Copyright © 2018 UmairAFzal. All rights reserved.
//

import UIKit
import ObjectMapper

//protocol SuccessfullPopupViewControllerDelegate {
//    func didTappedContinueButton(viewController: SuccessfullPopupViewController)
//}

protocol GetTemporaryControllerDelegate {
    func didTappedVerifyButton()
}

class PhoneNumberConfirmationVC: UIViewController {

    // MARK: - IBOutlets & Variables
    
    @IBOutlet weak var backgroundView: UIView!
    @IBOutlet weak var phoneNumberLabel: UILabel!
    @IBOutlet weak var continueButton: TradesMenButton!
    @IBOutlet weak var cancelButton: TradesMenButton!
    var delegate : GetTemporaryControllerDelegate?
    
    var instructions = ""
    
    // MARK: - UIViewController Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        print(instructions)
        phoneNumberLabel.text = "+1 \(instructions)"
        setupViewControllerUI()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        backgroundView.roundCorners(uiViewCorners: .top, radius: 4.0)
        cancelButton.setTitleColor(#colorLiteral(red: 0.5764705882, green: 0.5843137255, blue: 0.6352941176, alpha: 1), for: .normal)
        cancelButton.backgroundColor = UIColor.white
        cancelButton.borderColor = UIColor.buttonPrimary()
        cancelButton.borderWidth = 1
    }
    
    // MARK:- UIViewController Helper Methods
    
    func setupViewControllerUI() {
        
        
        
    }
    
    func setupNavigationControllerUI() {
        
    }
    
    
    func getTemporaryPassword() {
        
        APIClient.shared.forgotPassword(withNumber: instructions) { (result, error) in
            Utility.hideLoading(viewController: self)
            
            if error != nil {
                error?.showErrorBelowNavigation(viewController: self)
                
            } else {
                
                if let code = Mapper<TemporaryPassword>().map(JSONObject: result) {
                    
                    //////////
                    
                    
                    #if Staging
                    NSError.showErrorWithMessage(message: "Temporary Password is \(code.password)", viewController: self, type: .success)
                    #endif
                    if kBaseUrl.contains("stagingapi")
                    {
                        NSError.showErrorWithMessage(message: "Temporary Password is \(code.password)", viewController: self, type: .success, topConstraint:25)
                    }
                    DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + 1) {
                        
                        let alert = UIAlertController(title: "Alert", message: "Your password is sent to your registered phone number! Kindly login with that password.", preferredStyle: UIAlertController.Style.alert)
                        alert.addAction(UIAlertAction(title: "Okay", style: .default, handler: { action in
                            self.delegate?.didTappedVerifyButton()
                            self.dismiss(animated: true, completion: nil)
                        }))
                        self.present(alert, animated: true, completion: nil)
                    }
                    //////////
                    
                }
            }
        }
        
    }
    
    // MARK: - Selectors
    
    // MARK: - IBActions
    
    @IBAction func continueButtonTapped(_ sender: Any) {
        
        getTemporaryPassword()
    }
    
    @IBAction func cancelButtonTapped(_ sender: Any) {
        
        dismiss(animated: true, completion: nil)
    }
    
    // MARK: - Private Methods

}
