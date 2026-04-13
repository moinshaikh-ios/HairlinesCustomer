//
//  VerficationViewController.swift
//  Runnahs
//
//  Created by Zeeshan@MobInspire on 09/05/2018.
//  Copyright © 2018 MobInspire. All rights reserved.
//

import UIKit
import ObjectMapper

class VerficationViewController: UIViewController {

    // MARK: - Variables And Constants
    
    @IBOutlet weak var firstTextField: VTUITextField!
    @IBOutlet weak var secondTextField: VTUITextField!
    @IBOutlet weak var thirdTextField: VTUITextField!
    @IBOutlet weak var fourthTextField: VTUITextField!
    
    @IBOutlet weak var verifyCodeButton: TradesMenButton!
    
    @IBOutlet weak var detailLabel: UILabel!
    
    var phoneNumber = ""
    var code = ""
    var countryCode = ""
    var isSignUp = false
    var isFaceBook = false
    var isApple = false
    var dataSource = Mapper<Account>().map(JSONObject: [:])!
    
    // MARK:- UIViewController Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        setupViewControllerUI()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
    }
    
    // MARK: - UIViewController Helper Methods
    
    func setupViewControllerUI() {
        detailLabel.text = "Please enter your verify code we have sent to your phone numer ".localized + countryCode + phoneNumber
        
        if isSignUp {
            ///setupLargeNavigationbar(title: "Sign Up".localized, detail: "", icon: nil)
            setUPNavigationbar(title: "Sign Up".localized, detail: "", viewController: self)
        } else {
            ///setupLargeNavigationbar(title: "Sign In".localized, detail: "", icon: nil)
            setUPNavigationbar(title: "Sign In".localized, detail: "", viewController: self)
        }
        
        firstTextField.isVerificationCodeTextField = true
        secondTextField.isVerificationCodeTextField = true
        thirdTextField.isVerificationCodeTextField = true
        fourthTextField.isVerificationCodeTextField = true
        firstTextField.textAlignment = .center
        secondTextField.textAlignment = .center
        thirdTextField.textAlignment = .center
        fourthTextField.textAlignment = .center
        firstTextField.addTarget(self, action: #selector(self.textFieldDidChange(textField:)), for: UIControl.Event.editingChanged)
        secondTextField.addTarget(self, action: #selector(self.textFieldDidChange(textField:)), for: UIControl.Event.editingChanged)
        thirdTextField.addTarget(self, action: #selector(self.textFieldDidChange(textField:)), for: UIControl.Event.editingChanged)
        fourthTextField.addTarget(self, action: #selector(self.textFieldDidChange(textField:)), for: UIControl.Event.editingChanged)
        
        //#if Staging
        NSError.showErrorWithMessage(message: "Verification Code is \(code)", viewController: self, type: .success)
       // #endif

    }
    

    // MARK: - IBActions
    
    @IBAction func verifyButtonTapped(_ sender: TradesMenButton) {
        
        verifyCode()
    }
    
    @IBAction func resendButtonTapped(_ sender: UIButton) {
        resendVerificationCode()
    }
    
    @IBAction func changeNumberButtonTapped(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    // MARK: - Selectors
    
    @objc func textFieldDidChange(textField: UITextField) {
        let text = textField.text
        
        if text?.utf16.count == 1 {
            
            switch textField {
                
            case firstTextField:
                secondTextField.becomeFirstResponder()
                break
                
            case secondTextField:
                thirdTextField.becomeFirstResponder()
                break
                
            case thirdTextField:
                fourthTextField.becomeFirstResponder()
                break
                
            case fourthTextField:
                fourthTextField.resignFirstResponder()
                break
                
            default:
                break
            }
        }
    }
    
    // MARK: - Private Methods
    
    func verifyCode() {
        
        guard isValidInput() else {
            return
        }
        
        Utility.showLoading(viewController: self)
        
        if !isFaceBook && !isApple {
            
            APIClient.shared.verifyCode(withNumber: phoneNumber, countryCode: countryCode, code: code, isSignUp: isSignUp) { (result, error) in
                
                Utility.hideLoading(viewController: self)
                
                if error != nil {
                    error?.showErrorBelowNavigation(viewController: self)
                    
                } else {
                    
                    if let data = Mapper<Account>().map(JSONObject: result) {
                        self.dataSource = data
                        Utility.saveUserDataInDefaults(data: data)
                        
                        if data.isSignUpCompleted {
                            User.shared.isLoggedIn = true
                            UserDefaults.standard.set(true, forKey: kIsUserLoggedIn)
                            Utility.setupHomeViewController()
                            
                        } else {
                            let signUpFirstViewController = SignUpFirstViewController()
                            signUpFirstViewController.addCustomBackButton(isLargeNavigation: true)
                            
                            self.navigationController?.pushViewController(signUpFirstViewController, animated: true)
                        }
                    }
                }
            }
            
        } else {
            
            APIClient.shared.verifyCode(withNumber: phoneNumber, countryCode: countryCode, code: code,isSignUp: false) { (result, error) in
                Utility.hideLoading(viewController: self)
                
                if error != nil {
                    error?.showErrorBelowNavigation(viewController: self)
                    
                } else {
                    
                    if let data = Mapper<Account>().map(JSONObject: result) {
                        self.dataSource = data
                        Utility.saveUserDataInDefaults(data: data)
                        
                        if data.isSignUpCompleted {
                            User.shared.isLoggedIn = true
                            UserDefaults.standard.set(true, forKey: kIsUserLoggedIn)
                            Utility.setupHomeViewController()
                            
                        } else {
                            let signUpFirstViewController = SignUpFirstViewController()
                            signUpFirstViewController.isFacebook = true
                            signUpFirstViewController.addCustomBackButton(isLargeNavigation: true)
                            
                            self.navigationController?.pushViewController(signUpFirstViewController, animated: true)
                        }
                    }
                }
            }
        }
    }
    
    func resendVerificationCode() {
        
        Utility.showLoading(viewController: self)
        
        
        APIClient.shared.signIn(withNumber: phoneNumber, password: "", countryCode: countryCode, isSignUp: isSignUp) { (result, error) in
            Utility.hideLoading(viewController: self)
            
            if error != nil {
                error?.showErrorBelowNavigation(viewController: self)
                
            } else {
                //NSError.showErrorWithMessage(message: "Verification code resent successfully!".localized, viewController: self, type: .success, topConstraint: 0)
                guard let code = result?["verificationCode"] else { return }
               // #if Staging
                NSError.showErrorWithMessage(message: "Verification Code is \(code!)", viewController: self, type: .success)
              //  #endif
            }
        }
    }
    
    func isValidInput() -> Bool {
        
        if firstTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true || secondTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true || thirdTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true || fourthTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true {
            NSError.showErrorWithMessage(message: "Enter Verification Code".localized, viewController: self)
            return false
            
        }
        code = firstTextField.text! + secondTextField.text! + thirdTextField.text! + fourthTextField.text!
        return true
    }
}
