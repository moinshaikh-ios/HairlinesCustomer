//
//  SignInViewController.swift
//  TradesMen Worker
//
//  Created by Umer mac on 09/01/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit
import ObjectMapper
import FacebookLogin
import FBSDKLoginKit
import AuthenticationServices

class SignInViewController: UIViewController {

    //MARK:- Variables & Constants
    var isSignUp = false
    var isFaceBook = false
    var isApple = false
    @IBOutlet weak var phoneNumberTextField: Boon4TextField!
    @IBOutlet weak var countryCodeLabel: UILabel!
    @IBOutlet weak var selectCountryCodeButton: UIButton!
    
    @IBOutlet weak var signInSignUPButton: GetTightButton!
    @IBOutlet weak var smallSignInUPButton: UIButton!
    @IBOutlet weak var forgotPasswordButton: UIButton!
    
    @IBOutlet weak var accountLabel: UILabel!
    
    @IBOutlet weak var cardView: UIView!
    
    @IBOutlet weak var dropDownCC: UIView!
    
    
    @IBOutlet weak var passwordTextField: VTUITextField!
    @IBOutlet weak var passwordView: UIView!
    @IBOutlet weak var passwordVisibilityButton: UIButton!
    
    @IBOutlet weak var faceSignUpButton: UIButton!
    @IBOutlet weak var appleSignUpButton: UIButton!
    
    var isForgotPassword = false
    
    var socialToken = ""
    
    //MARK:- UIViewController Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
            countryCodeLabel.text = "+1"
            User.shared.countryCode = "+1"
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        setUpUIViewController()
        signInSignUPButton.setup()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
//        cardView.layer.applyShadow()
    }
    
    //MARK:- UIViewController Helper Methods
    
    func setUpUIViewController() {
        
        let smallSignInUPButtonAttrs:[NSAttributedString.Key: Any] = [
            .foregroundColor: #colorLiteral(red: 0.1333333333, green: 0.1764705882, blue: 0.3882352941, alpha: 1),
            .font: UIFont.appThemeMediumFontWithSize(14.0),
            .underlineStyle: NSUnderlineStyle.single.rawValue]
        
        if isSignUp {
            ///setupLargeNavigationbar(title: "Sign Up".localized, detail: "",icon: nil)
            setUPNavigationbar(title: "Sign Up".localized, detail: "", viewController: self)
            signInSignUPButton.setTitle("SIGN UP NOW".localized.uppercased(), for: .normal)
            
            let attributedString = NSMutableAttributedString(string: "SIGN IN", attributes:smallSignInUPButtonAttrs)
            smallSignInUPButton.setAttributedTitle(attributedString, for: .normal)
            
            accountLabel.text = "Already have an account?".localized
            
            phoneNumberTextField.text = ""
            passwordTextField.text = ""
            
            passwordView.isHidden = true
            forgotPasswordButton.isHidden = true
            faceSignUpButton.isHidden = true
            appleSignUpButton.isHidden = true
            
            
        } else {
            ///setupLargeNavigationbar(title: "Sign In".localized, detail: "".localized,icon: nil)
            setUPNavigationbar(title: "Sign In".localized, detail: "", viewController: self)
            signInSignUPButton.setTitle("SIGN IN".localized.uppercased(), for: .normal)
            
            let attributedString = NSMutableAttributedString(string: "SIGN UP", attributes:smallSignInUPButtonAttrs)
            smallSignInUPButton.setAttributedTitle(attributedString, for: .normal)
            
            accountLabel.text = "Don't have an account?".localized
            
            phoneNumberTextField.text = ""
            passwordTextField.text = ""
            
            passwordView.isHidden = false
            forgotPasswordButton.isHidden = false
            //faceSignUpButton.isHidden = false
            appleSignUpButton.isHidden = false
            
        }
        
        phoneNumberTextField.backgroundColor = .clear
//        dropDownCC.layer.applyShadow()
        //signInSignUPButton.setDisabled()
        
        cardView(textField: passwordTextField)
        cardView(textField: passwordView)
        
        
        passwordTextField.borderStyle = .none
        passwordTextField.isSecureTextEntry = true
    }
    
    
    func cardView(textField: VTUITextField) {
        textField.layoutIfNeeded()
        
        //To apply Shadow
        textField.layer.masksToBounds = false
        textField.layer.cornerRadius = 2.0
        textField.layer.backgroundColor = UIColor.white.cgColor
        textField.layer.borderColor = UIColor.clear.cgColor
        textField.layer.borderWidth = 0.0
        textField.layer.shadowColor = UIColor.clear.cgColor
        textField.layer.shadowOffset = CGSize.zero
        textField.layer.shadowOpacity = 0.0
        textField.layer.shadowRadius = 0.0
    }

    func cardView(textField: UIView) {
        textField.layoutIfNeeded()
        
        //To apply Shadow
        textField.layer.masksToBounds = false
        textField.layer.cornerRadius = 2.0
        textField.layer.backgroundColor = UIColor.white.cgColor
        textField.layer.borderColor = #colorLiteral(red: 0.8784313725, green: 0.8784313725, blue: 0.8784313725, alpha: 1)
        textField.layer.borderWidth = 1.0
        textField.layer.shadowColor = UIColor.clear.cgColor
        textField.layer.shadowOffset = CGSize.zero
        textField.layer.shadowOpacity = 0.0
        textField.layer.shadowRadius = 0.0
    }
    
    func sendVerificationCode() {
        phoneNumberTextField.resignFirstResponder()
        
        Utility.showLoading(viewController: self)
        
        if !isFaceBook && !isApple {
            APIClient.shared.signIn(withNumber: phoneNumberTextField.text!, password: passwordTextField.text!, countryCode: countryCodeLabel.text!, isSignUp: isSignUp) { (result, error) in
                Utility.hideLoading(viewController: self)
                
                if error != nil {
                    error?.showErrorBelowNavigation(viewController: self)
                    
                } else {
                    
                    if let code = Mapper<VerificationCode>().map(JSONObject: result) {
                        
                        if self.isSignUp {
                            let verficationViewController = VerficationViewController()
                            verficationViewController.addCustomBackButton(isLargeNavigation: true)
                            verficationViewController.isSignUp = self.isSignUp
                            verficationViewController.isFaceBook = self.isFaceBook
                            verficationViewController.isApple = self.isApple
                            verficationViewController.code = code.code
                            verficationViewController.countryCode = self.countryCodeLabel.text!
                            verficationViewController.phoneNumber = self.phoneNumberTextField.text!
                            
                            self.navigationController?.pushViewController(verficationViewController, animated: true)
                        } else {
                            
                            if let data = Mapper<Account>().map(JSONObject: result) {
                            Utility.saveUserDataInDefaults(data: data)
                                
                            if data.isSignUpCompleted {
                                User.shared.isLoggedIn = true
                                UserDefaults.standard.set(true, forKey: kIsUserLoggedIn)
                                Utility.setupHomeViewController()
                                
                            }
                                
                            
                            }
                        }
                        
                        
                    }
                }
            }
            
        } else {
            
            APIClient.shared.addNumberUsingFB(withNumber: countryCodeLabel.text!, phoneNumber:phoneNumberTextField.text! ) { (result, error) in
                Utility.hideLoading(viewController: self)
                
                if error != nil {
                    error?.showErrorBelowNavigation(viewController: self)
                    
                } else {
                    
                    let key = (result)! as! [String:String]
                    let authCode = key["verificationCode"]! as String
                    
                    let verficationViewController = VerficationViewController()
                    verficationViewController.addCustomBackButton(isLargeNavigation: true)
                    verficationViewController.isSignUp = self.isSignUp
                    verficationViewController.isFaceBook = self.isFaceBook
                    verficationViewController.isApple = self.isApple
                    verficationViewController.code = authCode
                    verficationViewController.countryCode = self.countryCodeLabel.text!
                    verficationViewController.phoneNumber = self.phoneNumberTextField.text!
                    
                    self.navigationController?.pushViewController(verficationViewController, animated: true)
                }
            }
        }
        
        
        
        
        
        
        
    }
    
    func verifyPhoneNumber() {
        /*
        let alert = UIAlertController.init(title:"Verify your phone number!".localized, message: phoneNumberTextField.text!, preferredStyle: UIAlertController.Style.actionSheet)

        let ok = UIAlertAction(title:"Verify".localized, style: UIAlertAction.Style.default) { (action) in

            self.getTemporaryPassword()
        }

        let cancelAction = UIAlertAction(title:"Cancel".localized, style: UIAlertAction.Style.cancel)

        alert.addAction(ok)
        
        alert.addAction(cancelAction)

        self.present(alert, animated: true, completion: nil)
        */
        
        let jobInstructionView = PhoneNumberConfirmationVC()
        jobInstructionView.delegate = self
        jobInstructionView.instructions = phoneNumberTextField.text!
        jobInstructionView.modalPresentationStyle = .overCurrentContext
        
        self.present(jobInstructionView, animated: true, completion: nil)
        
    }
    
    
    //MARK:- IBActions
    
    @IBAction func appleSignInButtonTapped(_ sender: Any) {
        
        if #available(iOS 13.0, *) {
            let appleIDProvider = ASAuthorizationAppleIDProvider()
            let request = appleIDProvider.createRequest()
            
            request.requestedScopes = [.fullName, .email]
            let authorizationController = ASAuthorizationController(authorizationRequests: [request])
            authorizationController.delegate = self
            authorizationController.performRequests()
        } else {
            // Fallback on earlier versions
        }
    }
    
    @IBAction func facebookSignInButtonTapped(_ sender: Any) {
        
        let loginManager = LoginManager()
        loginManager.logOut()
        LoginManager().logOut()
        loginManager.logIn(permissions: [ .publicProfile,.email ], viewController: self) { loginResult in
            
            switch loginResult {
            case .failed(let error):
                print(error)
                LoginManager().logOut()
                LoginManager().logOut()
            case .cancelled:
                print("User cancelled login.")
                LoginManager().logOut()
                LoginManager().logOut()
            case .success( _, _, let accessToken):
                print("Logged in! is \(accessToken.tokenString)")
                self.socialToken = accessToken.tokenString
                
                Utility.showLoading(viewController: self)
                
                APIClient.shared.signInUsingFaceBook(withToken: accessToken.tokenString, { (result, error) in
                    Utility.hideLoading(viewController: self)
                    
                    if error != nil {
                        error?.showErrorBelowNavigation(viewController: self)
                        
                    } else {
                        
                        if let data = Mapper<Account>().map(JSONObject: result) {
                            Utility.saveUserDataInDefaults(data: data)
                            if data.isSignUpCompleted {
                                User.shared.isLoggedIn = true
                                UserDefaults.standard.set(true, forKey: kIsUserLoggedIn)
                                Utility.setupHomeViewController()
                                
                            } else {
                                
                                if data.isPhoneNumberRequired {
                                    let signInViewController = SignInViewController()
                                    signInViewController.addCustomBackButton(isLargeNavigation: true)
                                    signInViewController.isSignUp = true
                                    signInViewController.isFaceBook = true
                                    signInViewController.navigationController?.setupAppThemeNavigationBar()
                                    
                                    self.navigationController?.pushViewController(signInViewController, animated: false)
                                    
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
                )
            }
        }
    }
    
    @IBAction func passwordVisibilityButtonTapped(_ sender: Any) {
        
        if passwordVisibilityButton.currentImage == #imageLiteral(resourceName: "btn_view_password") {
            passwordVisibilityButton.setImage(#imageLiteral(resourceName: "btn_hide_password"), for: .normal)
            passwordTextField.isSecureTextEntry = false
            
        } else {
            passwordVisibilityButton.setImage(#imageLiteral(resourceName: "btn_view_password"), for: .normal)
            passwordTextField.isSecureTextEntry = true
        }
        
    }
    
    @IBAction func selectCountryCodeButtonTapped(_ sender: UIButton) {
        self.dropDownCC.isHidden = false
    }
    
    @IBAction func pakistanCCTapped(_ sender: UIButton) {
       
        countryCodeLabel.text = "+1"
        User.shared.countryCode = "+1"
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.01) {
            self.dropDownCC.isHidden = true
        }
  
    }
    
    @IBAction func americaCCTapped(_ sender: Any) {
        
        countryCodeLabel.text = "+1"
        User.shared.countryCode = "+1"
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.01) {
            self.dropDownCC.isHidden = true
        }

    }
    
    @IBAction func signInSignUpButtonTapped(_ sender: TradesMenButton?) {
        if (phoneNumberTextField.text?.isEmpty)! {
            NSError.showErrorWithMessage(message: "Enter Phone Number".localized, viewController: self)
            return
        }
        
        if !isSignUp && !isForgotPassword {
            if passwordTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true {
                NSError.showErrorWithMessage(message: "Enter password!", viewController: self)
                return
                
            }
        }
        
        if isForgotPassword {
            verifyPhoneNumber()
        } else {
            sendVerificationCode()
        }
        
    }
    
    @IBAction func forgotPasswordButtonTapped(_ sender: UIButton) {
        
        isForgotPassword = true
        
        ///setupLargeNavigationbar(title: "Forgot Password".localized, detail: "",icon: nil)
        setUPNavigationbar(title: "Forgot Password".localized, detail: "", viewController: self)
        signInSignUPButton.setTitle("RETRIEVE PASSWORD".localized.uppercased(), for: .normal)
        
        forgotPasswordButton.isHidden = true
        passwordView.isHidden = true
        faceSignUpButton.isHidden = true
        appleSignUpButton.isHidden = true
        
        //let signUpFirstViewController = SignUpFirstViewController()
        //signUpFirstViewController.addCustomBackButton(isLargeNavigation: true)
        
        //self.navigationController?.pushViewController(signUpFirstViewController, animated: true)
        
    }
    
    @IBAction func smallSignInUPButtonTapped(_ sender: UIButton) {
        isForgotPassword = false
        isSignUp = !isSignUp
        setUpUIViewController()
    }
    
//    @IBAction func facebookSignUpButtonTapped(_ sender: Any) {
//
//        let loginManager = LoginManager()
//        loginManager.logIn(readPermissions: [ .publicProfile,.email ], viewController: self) { loginResult in
//
//            switch loginResult {
//            case .failed(let error):
//                print(error)
//                FBSDKLoginManager().logOut()
//                LoginManager().logOut()
//            case .cancelled:
//                print("User cancelled login.")
//                FBSDKLoginManager().logOut()
//                LoginManager().logOut()
//            case .success( _, _, let accessToken):
//                print("Logged in! is \(accessToken.authenticationToken)")
//
//                Utility.showLoading(viewController: self)
//
//                APIClient.shared.signInUsingFaceBook(withToken: accessToken.authenticationToken, { (result, error) in
//                    Utility.hideLoading(viewController: self)
//
//                    if error != nil {
//                        error?.showErrorBelowNavigation(viewController: self)
//
//                    } else {
//
//                        if let data = Mapper<Account>().map(JSONObject: result) {
//                            Utility.saveUserDataInDefaults(data: data)
//                            if data.isSignUpCompleted {
//                                User.shared.isLoggedIn = true
//                                UserDefaults.standard.set(true, forKey: kIsUserLoggedIn)
//                                Utility.setupHomeViewController()
//
//                            } else {
//
//                                if data.isPhoneNumberRequired {
//                                    self.isSignUp = true
//                                    self.isFaceBook = true
//                                    self.signInSignUpButtonTapped(nil)
//                                    // Show
//                                } else {
//                                    let signUpFirstViewController = SignUpFirstViewController()
//                                    signUpFirstViewController.isFacebook = true
//                                    signUpFirstViewController.addCustomBackButton(isLargeNavigation: true)
//
//                                    self.navigationController?.pushViewController(signUpFirstViewController, animated: true)
//                                }
//                            }
//                        }
//                    }
//                })
//            }
//        }
//    }
}


extension SignInViewController: SelectCountryViewControllerDelegate {
    
    func didSelectCuontry(code: String) {
        User.shared.countryCode = code
        countryCodeLabel.text = code
    }
}




extension SignInViewController: GetTemporaryControllerDelegate {
    func didTappedVerifyButton() {
        self.isForgotPassword = false
        self.isSignUp = false
        self.setUpUIViewController()
    }
    
    
}


extension SignInViewController: ASAuthorizationControllerDelegate {
    @available(iOS 13.0, *)
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        if let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential {
            let userIdentifier = appleIDCredential.user
            let fullName = appleIDCredential.fullName
            let email = appleIDCredential.email
            
            print("User id is \(userIdentifier) \n Full Name is \(String(describing: fullName)) \n Email id is \(String(describing: email))")
            
            APIClient.shared.appleSignup(firstName: fullName?.givenName ?? "", lastName: fullName?.familyName ?? "", email: email ?? "", appleId: userIdentifier) { (result, error) in
              
                Utility.hideLoading(viewController: self)
                
                if error != nil {
                    error?.showErrorBelowNavigation(viewController: self)
                    
                } else {
                    
                    if let data = Mapper<Account>().map(JSONObject: result) {
                        Utility.saveUserDataInDefaults(data: data)
                        if data.isSignUpCompleted {
                            User.shared.isLoggedIn = true
                            UserDefaults.standard.set(true, forKey: kIsUserLoggedIn)
                            Utility.setupHomeViewController()
                            
                        } else {
                            
                            if data.isPhoneNumberRequired {
                                let signInViewController = SignInViewController()
                                signInViewController.addCustomBackButton(isLargeNavigation: true)
                                signInViewController.isSignUp = true
                                signInViewController.isApple = true
                                signInViewController.navigationController?.setupAppThemeNavigationBar()
                                
                                self.navigationController?.pushViewController(signInViewController, animated: false)
                                
                            } else {
                                let signUpFirstViewController = SignUpFirstViewController()
                                signUpFirstViewController.isApple = true
                                signUpFirstViewController.addCustomBackButton(isLargeNavigation: true)
                                
                                self.navigationController?.pushViewController(signUpFirstViewController, animated: true)
                            }
                        }
                    }
                }
                
            }
            
        }
        
    }
}
