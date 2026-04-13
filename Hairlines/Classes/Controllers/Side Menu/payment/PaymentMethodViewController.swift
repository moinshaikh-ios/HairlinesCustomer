//
//  PaymentMethodViewController.swift
//  Move Big
//
//  Created by Apple on 25/06/2018.
//  Copyright © 2018 MobInspire. All rights reserved.
//

import UIKit
import Stripe
import ObjectMapper

class PaymentMethodViewController: UIViewController {
    @IBOutlet weak var containerView : UIView?
    @IBOutlet weak var cardNoTextField: VTUITextField!
    @IBOutlet weak var expiryDateTextField: VTUITextField!
    @IBOutlet weak var CvvTextField: VTUITextField!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        let tap = UITapGestureRecognizer.init(target: self, action: #selector(self.hidepaymentVc))
        self.view.isUserInteractionEnabled = true
        tap.delegate = self
        tap.cancelsTouchesInView = false
        self.view.addGestureRecognizer(tap)
        setupViewControllerUI()
        // Do any additional setup after loading the view.
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
    }
    
    func setupViewControllerUI() {
        cardNoTextField.isCreditCardTextField = true
        expiryDateTextField.isExpirayDateTextField = true
        CvvTextField.isCvvField = true
        loadData()
    }
    
    @IBAction func cancelButtonTapped(_ sender: Any) {
        dismiss(animated: true, completion: nil)
    }
    
    @IBAction func hidepaymentVc() {
        self.dismiss(animated: true, completion: nil)
    }
    
    @IBAction func doneButtonTapped() {
        
        if cardNoTextField.text == "" {
            cardNoTextField.lineColor = UIColor.red
            NSError.showErrorWithMessage(message: "Enter Credit card no.", viewController: self)
            
        } else if expiryDateTextField.text == "" {
            cardNoTextField.lineColor = UIColor.red
            NSError.showErrorWithMessage(message: "Enter expiry date", viewController: self)
            
        } else if CvvTextField.text == "" {
            CvvTextField.lineColor = UIColor.red
            NSError.showErrorWithMessage(message: "Enter CVV no.", viewController: self)
            
        } else {
            validateCard()
        }
    }
    
    
    // MARK: - Private methods
    
    // MARK: - Private Methods
    
    func loadData() {
    }
    
    func validateCard() {
        Utility.showLoading(viewController: self)
        
        let stripCardParams = STPCardParams()
        
        // Split the expiration date to extract Month & Year
        let expirationDate = self.expiryDateTextField.text?.components(separatedBy: "/")

        var expMonth = 0, expYear = 0
        
        if let exMonth = ((expirationDate?.count)! > 0 ? expirationDate![0] : "01") as String? {
            expMonth = Int(exMonth)!
        }
        if let exYear = ((expirationDate?.count)! > 1 ? expirationDate![1] : "01") as String? {
            expYear = Int(exYear)!
        }
        // Send the card info to Strip to get the token
        stripCardParams.number = self.cardNoTextField.text
        stripCardParams.cvc = self.CvvTextField.text
        stripCardParams.expMonth = UInt(expMonth)
        stripCardParams.expYear = UInt(expYear)
        
        if STPCardValidator.validationState(forCard: stripCardParams) == .valid {
            
            STPAPIClient.shared().createToken(withCard: stripCardParams, completion: { (token, error) -> Void in
                
                if error != nil {
                    (error! as NSError).showErrorBelowNavigation(viewController: self)
                    Utility.hideLoading(viewController: self)
                    
                    return
                }
                
                self.sendTokenToServer(token: (token?.tokenId)!)
            })
            
        } else {
            Utility.hideLoading(viewController: self)
            NSError.showErrorWithMessage(message: "Invalid card info", viewController: self, type: .error)
        }
    }
    
    func sendTokenToServer(token: String) {
        
    }
    
    // Gesture delegate method
    
    override func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        if touch.view == self.view {
            return true
        }
        return false
    }
}
