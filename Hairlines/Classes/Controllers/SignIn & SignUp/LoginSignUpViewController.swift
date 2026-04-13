//
//  LoginSignUpViewController.swift
//  TradesMen Worker
//
//  Created by Umer mac on 09/01/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit
import FacebookLogin
import FBSDKLoginKit
import ObjectMapper
import AuthenticationServices



class LoginSignUpViewController: UIViewController {
    
    //MARK:- Variables & Constants
    
    @IBOutlet weak var signUpButton: UIButton!
    @IBOutlet weak var signInButton: UIButton!
    @IBOutlet weak var faceSignUpButton: UIButton!
    @IBOutlet weak var appleSignUpButton: UIButton!
    
    var signIn = Mapper<SignIn>().map(JSON: [:])!
    
    var socialToken = ""
    
    //MARK:- UIViewController Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        self.navigationController?.navigationBar.isHidden = true
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.navigationController?.navigationBar.isHidden = false
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
    }
    
    //MARK:- UIViewController Helper Methods
    
    //MARK:- IBActions
    
    @IBAction func signUPButtonTapped(_ sender: UIButton) {
        
        if validate() {
            let signInViewController = SignInViewController()
            signInViewController.addCustomBackButton(isLargeNavigation: true)
            signInViewController.isSignUp = true
            signInViewController.navigationController?.setupAppThemeNavigationBar()
            
            self.navigationController?.pushViewController(signInViewController, animated: false)
        }
    }
    
    @IBAction func signInButtonTapped(_ sender: UIButton) {
        if validate() {
            let signInViewController = SignInViewController()
            signInViewController.addCustomBackButton(isLargeNavigation: true)
            signInViewController.isSignUp = false
            signInViewController.navigationController?.setupAppThemeNavigationBar()
            
            self.navigationController?.pushViewController(signInViewController, animated: false)
        }
    }
    
    @IBAction func guestButtonTapped(_ sender: Any) {
        
        if validate() {
            Utility.showLoading(viewController: self)
            
            APIClient.shared.signUpGuest() { (result, error) in
                Utility.hideLoading(viewController: self)
                
                if error != nil {
                    error?.showErrorBelowNavigation(viewController: self)
                    
                } else {
                    
                    if let data = Mapper<Account>().map(JSONObject: result) {
                        Utility.saveUserDataInDefaults(data: data)
                        
                        User.shared.isLoggedIn = true
                        
                        UserDefaults.standard.set(true, forKey: kIsUserLoggedIn)
                        UserDefaults.standard.set(true, forKey: kIsGuestUserLoggedIn)
                        Utility.setupHomeViewController()
                    }
                }
            }
        }
    }
    
    @IBAction func appleSignUpButtonTapped(_ sender: Any) {
        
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
    
    @IBAction func facebookSignUpButtonTapped(_ sender: Any) {
        
        let loginManager = LoginManager()
        
        loginManager.logOut()
        
        loginManager.logIn(permissions: [ .publicProfile,.email ], viewController: self) { loginResult in
            
            switch loginResult {
            case .failed(let error):
                
                print(error)
                loginManager.logOut()
                
            case .cancelled:
                
                print("User cancelled login.")
                loginManager.logOut()
                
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
    
    func validate() -> Bool {
        var isValid = false
        
        #if IOS_SIMULATOR
        print("It's an iOS Simulator")
        isValid = true
        #else
        
        if let token = UserDefaults.standard.string(forKey: kDeviceToken), !token.isEmpty {
            isValid = true
        } else {
            DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + 0.2) {
                
                let alert = UIAlertController(title: "Alert", message: "Please check your network connectivity and try again", preferredStyle: UIAlertController.Style.alert)
                alert.addAction(UIAlertAction(title: "Okay", style: .default, handler: { action in
                }))
                self.present(alert, animated: true, completion: nil)
            }
            
            //Utility.presentAlertOnViewController(kAppname, message: "Please enable Push Notificaitons from settings to continue", viewController: self)
        }
        #endif
        
        return isValid
    }
}

extension LoginSignUpViewController: ASAuthorizationControllerDelegate {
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
