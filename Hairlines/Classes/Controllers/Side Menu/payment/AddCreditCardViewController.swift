//
//  AddCreditCardViewController.swift
//  Labour Choice
//
//  Created by Umair on 17/07/2017.
//  Copyright © 2017 talha. All rights reserved.
//

import UIKit
import Stripe
import ObjectMapper
import PassKit

protocol AddCreditCardDelegate {
    func didFinishAddingCard()
}

class AddCreditCardViewController: UIViewController, BarButtonHandler {

    // MARK: Variables & Constants

    @IBOutlet weak var cardNoTextField: VTUITextField!
    @IBOutlet weak var expiryDateTextField: VTUITextField!
    @IBOutlet weak var CvvTextField: VTUITextField!
    @IBOutlet weak var applePayButton: PKPaymentButton!
    
    var delegate: AddCreditCardDelegate?
    var dataSource = Mapper<StripeCustomer>().map(JSON: [:])!
    
    var paymentSucceeded = false
    
    // MARK: UIViewController Methods

    override func viewDidLoad() {
        super.viewDidLoad()

        setupViewControllerUI()
        setupNavigationBarUI()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }

    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }

    // MARK: - UIViewController helper Methods

    func setupViewControllerUI() {
        cardNoTextField.isCreditCardTextField = true
        expiryDateTextField.isExpirayDateTextField = true
        CvvTextField.isCvvField = true
        //applePayButton.isEnabled = Stripe.deviceSupportsApplePay()
        applePayButton.addTarget(self, action: #selector(handleApplePayButtonTapped), for: .touchUpInside)
        cardNoTextField.keyboardType = .asciiCapableNumberPad
        CvvTextField.keyboardType = .asciiCapableNumberPad
        expiryDateTextField.keyboardType = .asciiCapableNumberPad
    }

    func setupNavigationBarUI() {
        ///setupLargeNavigationbar(title: "Add new credit card", detail: nil, icon: nil, imageUrl: nil, rightSpace: 80)
        setUPNavigationbar(title: "Add a new credit/debit card".localized, detail: "", viewController: self)
    }
    
    // MARK: - Selector
    
    @IBAction func confirmButton(sender: UIButton) {
        
        sender.backgroundColor = UIColor.buttonPrimary()
        
        if sender.tag == 0 { // add button tapped
            guard isValid() else { return }
            
            sender.isEnabled = false;
            sender.backgroundColor = UIColor.darkGray
            
            APIClient.shared.fetchClientSecret{(result, error) in let dictornay = result as? [String : AnyObject]
                
                if let dic = dictornay?["clientSecret"] as? String
                {
                    Utility.getUserDataFromDefaults()
                    self.clientSecretFetched(clientSecret: dic)
                    
                }
                print("Timer has started")
                DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                    print("Timer has ended")
                    sender.isEnabled = true;
                    sender.backgroundColor = UIColor.buttonPrimary()
                   }
            }
            
        } else if sender.tag == 1  { // cancel button tapped
            self.navigationController?.popViewController(animated: true)
        }
    }
    

    // MARK: - IBActions
    
    private func isValid() -> Bool {
        
        if cardNoTextField.text == "" {
            cardNoTextField.lineColor = UIColor.red
            NSError.showErrorWithMessage(message: "Enter Credit card no.", viewController: self)
            return false
            
        } else if expiryDateTextField.text == "" {
            cardNoTextField.lineColor = UIColor.red
            NSError.showErrorWithMessage(message: "Enter expiry date", viewController: self)
            return false
            
        } else if CvvTextField.text == "" || CvvTextField.text!.count<3
        {
            CvvTextField.lineColor = UIColor.red
            NSError.showErrorWithMessage(message: "Enter valid CVV no.", viewController: self)
            return false
        }
        return true
    }

    func validateCard(clientSecret:String = "") {
        
        let stripCardParams = STPPaymentMethodCardParams()
        // Split the expiration date to extract Month & Year
        let expirationDate = self.expiryDateTextField.text?.components(separatedBy: "/")
        let expMonth = Int((expirationDate?[0])!)
        let expYear = Int((expirationDate?[1])!)

        // Setup Stripe Card Params
        stripCardParams.number = self.cardNoTextField.text
        stripCardParams.cvc = self.CvvTextField.text
        stripCardParams.expMonth = NSNumber(value: expMonth!)
        stripCardParams.expYear = NSNumber(value: expYear!)

        // Fill in any billing details...
        let billingDetails = STPPaymentMethodBillingDetails()
        // billingDetails.address = stpAddress
        billingDetails.email = User.shared.email
        if User.shared.phoneNumber != ""{
        billingDetails.phone = User.shared.phoneNumber
        }
        // billingDetails.name = User.shared.fullName

        // Create Setup for 3D enrollment confirm parameters with the above
        let paymentMethodParams = STPPaymentMethodParams(card: stripCardParams, billingDetails: billingDetails, metadata: nil)
        let setupIntentParams = STPSetupIntentConfirmParams(clientSecret: clientSecret)
        setupIntentParams.paymentMethodParams = paymentMethodParams
        // setupIntentParams.useStripeSDK = true

        let paymentHandler = STPPaymentHandler.shared()
        paymentHandler.confirmSetupIntent(withParams: setupIntentParams, authenticationContext: self) { status, setupIntent, error in
        switch (status) {
        case .failed:
        // Setup failed
        NSError.showErrorWithMessage(message: error?.localizedDescription ?? "", viewController: self)
        return
        case .canceled:
        // Setup canceled
        break
        case .succeeded:
        self.sendTokenToServer(token: setupIntent?.paymentMethodID ?? "")

        // Setup succeeded
        break
        @unknown default:
        fatalError()
        break
        }
        }
        }
    
    //Adding new method for card validation with secretKey
    /*
    func validateCard() {
        Utility.showLoading(viewController: self)

        let stripCardParams = STPCardParams()

        // Split the expiration date to extract Month & Year
        let expirationDate = self.expiryDateTextField.text?.components(separatedBy: "/")
        let expMonth = Int((expirationDate?[0])!)
        let expYear = Int((expirationDate?[1])!)

        // Send the card info to Strip to get the token
        stripCardParams.number = self.cardNoTextField.text
        stripCardParams.cvc = self.CvvTextField.text
        stripCardParams.expMonth = UInt(expMonth!)
        stripCardParams.expYear = UInt(expYear!)

        if STPCardValidator.validationState(forCard: stripCardParams) == .valid {

            
            
            STPAPIClient.shared().createToken(withCard: stripCardParams, completion: { (token, error) -> Void in
                
                
                Utility.hideLoading(viewController: self)
                if error != nil {
                    (error! as NSError).showErrorBelowNavigation(viewController: self)
                    return
                }

                self.sendTokenToServer(token: (token?.tokenId)!)
            })

        } else {
            Utility.hideLoading(viewController: self)
            NSError.showErrorWithMessage(message: "Invalid card info", viewController: self, type: .error)
        }
    }
     */
    func sendTokenToServer(token: String, isfromApplePay: Bool = false) {
        
        dataSource.addCard(token: token, isFromApplePay: isfromApplePay, viewController: self) { (result, error) in
            
            if error == nil {
                if !isfromApplePay {
                    NSError.showErrorWithMessage(message: "Card added successfully", viewController: self, type: .success)
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                        self.navigationController?.popViewController(animated: true)
                    }
                } else {
                    self.dismiss(animated: true, completion: {
                        self.navigationController?.popViewController(animated: true)
                    })
                }
                
                self.delegate?.didFinishAddingCard()
            } else {
                NSError.showErrorWithMessage(message: error?.localizedDescription ?? "Error while adding card", viewController: self)
                if isfromApplePay {
                    self.dismiss(animated: true, completion: {})
                }
            }
        }
    }
    
    @objc func handleApplePayButtonTapped() {
        
        //        if Stripe.deviceSupportsApplePay() {
//        let merchantIdentifier = "merchant.com.harecut"
//        let paymentRequest = Stripe.paymentRequest(withMerchantIdentifier: merchantIdentifier, country: "US", currency: "USD")
//
//        //        // Configure the line items on the payment request
//        paymentRequest.paymentSummaryItems = [
//            //            PKPaymentSummaryItem(label: "HairLines", amount: 1.00, type: .pending),
//            // The final line should represent your company;
//            // it'll be prepended with the word "Pay" (i.e. "Pay iHats, Inc $50")
//            PKPaymentSummaryItem(label: "HairLines, Inc", amount: 1.00, type: .pending),
//        ]
//
//        // Present Apple Pay payment sheet
//        if Stripe.canSubmitPaymentRequest(paymentRequest),
//            let paymentAuthorizationViewController = PKPaymentAuthorizationViewController(paymentRequest: paymentRequest) {
//            paymentAuthorizationViewController.delegate = self
//            present(paymentAuthorizationViewController, animated: true)
//        } else {
//            // There is a problem with your Apple Pay configuration
//        }
        //        } else {
        //            NSError.showErrorWithMessage(message: "Your device doesn't support Apple Pay", viewController: self, type: .error)
        //        }
        
        
        let merchantIdentifier = "merchant.com.harecut"
        let paymentRequest = Stripe.paymentRequest(withMerchantIdentifier: merchantIdentifier, country: "US", currency: "USD")
        let paymentItem = PKPaymentSummaryItem.init(label: "Add Card", amount: NSDecimalNumber(value: 0))
        let paymentNetworks = [PKPaymentNetwork.amex, .discover, .masterCard, .visa]
        
        paymentRequest.currencyCode = "USD" // 1
        paymentRequest.countryCode = "US"
        paymentRequest.supportedNetworks = paymentNetworks
        paymentRequest.paymentSummaryItems = [paymentItem]
        
        guard let paymentVC = PKPaymentAuthorizationViewController(paymentRequest: paymentRequest) else {
            NSError.showErrorWithMessage(message: "Unable to Make Apple Pay Transaction.", viewController: self, topConstraint: 20)
            return
        }
        
        paymentVC.delegate = self
        self.present(paymentVC, animated: true, completion: nil)
    }
    
}

extension AddCreditCardViewController: PKPaymentAuthorizationViewControllerDelegate {
    
    @available(iOS 11.0, *)
    func paymentAuthorizationViewController(_ controller: PKPaymentAuthorizationViewController, didAuthorizePayment payment: PKPayment, handler: @escaping (PKPaymentAuthorizationResult) -> Void) {
        // Convert the PKPayment into a Token
        STPAPIClient.shared().createToken(with: payment) { token, error in
            guard let token = token else {
                // Handle the error
                return
            }
            let tokenID = token.tokenId
            // Send the token identifier to your server to create a Charge...
            // If the server responds successfully, set self.paymentSucceeded to YES
            
            self.paymentSucceeded = true
            
            self.sendTokenToServer(token: tokenID, isfromApplePay: true)
        }
    }
    
    func paymentAuthorizationViewControllerDidFinish(_ controller: PKPaymentAuthorizationViewController) {
        // Dismiss payment authorization view controller
        
        dismiss(animated: true, completion: {
            if (self.paymentSucceeded) {
                // Show a receipt page...
            } else {
                // Present error to customer...
            }
        })
    }
}
extension AddCreditCardViewController: STPAuthenticationContext {
    func authenticationPresentingViewController() -> UIViewController {
    return self
    }
    func clientSecretFetched(clientSecret: String) {
    validateCard(clientSecret: clientSecret.replacingOccurrences(of: "\"", with: ""))
    }
    }
