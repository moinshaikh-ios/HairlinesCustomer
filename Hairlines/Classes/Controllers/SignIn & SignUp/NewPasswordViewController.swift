//
//  NewPasswordViewController.swift
//  Cadre
//
//  Created by Akbar Khan on 12/08/2020.
//  Copyright © 2020 MobInspire. All rights reserved.
//

import UIKit

class NewPasswordViewController: UIViewController {

    
    
    
    //MARK:- Variables & Constants
    var isSignUp = false
    
    @IBOutlet weak var oldPasswordTextField: VTUITextField!
    @IBOutlet weak var oldPasswordVisibilityButton: UIButton!
    @IBOutlet weak var oldPasswordView: UIView!
    
    @IBOutlet weak var passwordTextField: VTUITextField!
    @IBOutlet weak var rePasswordTextField: VTUITextField!
    @IBOutlet weak var passwordView: UIView!
    @IBOutlet weak var rePasswordView: UIView!
    @IBOutlet weak var passwordVisibilityButton: UIButton!
    @IBOutlet weak var rePasswordVisibilityButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        setupViewControllerUI()
        
        cardView(textField: oldPasswordTextField)
        cardView(textField: oldPasswordView)
        cardView(textField: passwordTextField)
        cardView(textField: passwordView)
        cardView(textField: rePasswordTextField)
        cardView(textField: rePasswordView)
        
        //passwordTextField.isPassword = true
        //rePasswordTextField.isConfirmPassword = true
        
    }
    
    func cardView(textField: VTUITextField) {
        textField.layoutIfNeeded()
        
        //To apply Shadow
        textField.layer.masksToBounds = false
        textField.layer.cornerRadius = 6.0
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
        textField.layer.cornerRadius = 6.0
        textField.layer.backgroundColor = UIColor.white.cgColor
        textField.layer.borderColor = #colorLiteral(red: 0.8784313725, green: 0.8784313725, blue: 0.8784313725, alpha: 1)
        textField.layer.borderWidth = 1.0
        textField.layer.shadowColor = UIColor.clear.cgColor
        textField.layer.shadowOffset = CGSize.zero
        textField.layer.shadowOpacity = 0.0
        textField.layer.shadowRadius = 0.0
    }

    
    //MARK:- UIViewController Helper Methods

    func setupViewControllerUI() {
        
        oldPasswordTextField.borderColor = .none
        oldPasswordTextField.isSecureTextEntry = true
        passwordTextField.borderStyle = .none
        passwordTextField.isSecureTextEntry = true
        rePasswordTextField.borderStyle = .none
        rePasswordTextField.isSecureTextEntry = true
        ///setupLargeNavigationbar(title: "New Password".localized, detail: "",icon: nil)
        setUPNavigationbar(title: "New Password".localized, detail: "", viewController: self)
    }
    
    @IBAction func oldPasswordVisibilityButtonTapped(_ sender: Any) {
        
        if oldPasswordVisibilityButton.currentImage == #imageLiteral(resourceName: "btn_view_password") {
            oldPasswordVisibilityButton.setImage(#imageLiteral(resourceName: "btn_hide_password"), for: .normal)
            oldPasswordTextField.isSecureTextEntry = false
            
        } else {
            oldPasswordVisibilityButton.setImage(#imageLiteral(resourceName: "btn_view_password"), for: .normal)
            oldPasswordTextField.isSecureTextEntry = true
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
    @IBAction func rePasswordVisibilityButtonTapped(_ sender: Any) {
        
        if rePasswordVisibilityButton.currentImage == #imageLiteral(resourceName: "btn_view_password") {
            rePasswordVisibilityButton.setImage(#imageLiteral(resourceName: "btn_hide_password"), for: .normal)
            rePasswordTextField.isSecureTextEntry = false
            
        } else {
            rePasswordVisibilityButton.setImage(#imageLiteral(resourceName: "btn_view_password"), for: .normal)
            rePasswordTextField.isSecureTextEntry = true
        }
        
    }
    
    
    @IBAction func changePasswordButtonTapped(_ sender: Any) {
        
        if !isValidInput() {
            return
        }
        
        Utility.showLoading(viewController: self)
            APIClient.shared.changePassword(password: oldPasswordTextField.text!, newPassword: passwordTextField.text!) { (result, error) in
                Utility.hideLoading(viewController: self)
                
                if error == nil {
                    
                    NSError.showErrorWithMessage(message: "Password updated successfully!".localized, viewController: self, type: .success)
                    
                    DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + 1) {
                        if let navController = self.navigationController {
                            navController.popViewController(animated: true)
                        }
                    }
                    
                    
                } else {
                    error?.showErrorBelowNavigation(viewController: self)
                }
            }
        
        
    }
    

    
    func isValidInput() -> Bool {
         if oldPasswordTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true {
             NSError.showErrorWithMessage(message: "Enter old password!", viewController: self)
             return false
             
         } else if passwordTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true {
            NSError.showErrorWithMessage(message: "Enter new password!", viewController: self)
            return false
            
         } else if passwordTextField.text?.trimmingCharacters(in: .whitespaces).count ?? 0 < 8 {
            
            NSError.showErrorWithMessage(message: "Password must be atleast 8 characters!", viewController: self)
            return false
         } else if rePasswordTextField.text?.trimmingCharacters(in: .whitespaces).count ?? 0 < 8 {
            
            NSError.showErrorWithMessage(message: "Password must be atleast 8 characters!", viewController: self)
            return false
         } else if rePasswordTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true {
            NSError.showErrorWithMessage(message: "Enter confirm password!", viewController: self)
            return false
            
        } else if rePasswordTextField.text! != passwordTextField.text! {
            NSError.showErrorWithMessage(message: "New password and confirm password shoud be same!", viewController: self)
            return false
            
        } else if passwordTextField.text! == oldPasswordTextField.text! {
            NSError.showErrorWithMessage(message: "New password should be change!", viewController: self)
            return false
            
        }
         
        
        return true
    }
}
