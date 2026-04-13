//
//  SignUpFirstViewController.swift
//  Runnahs_Rider
//
//  Created by Umer mac on 31/05/2018.
//  Copyright © 2018 MobInspire. All rights reserved.
//

import UIKit
import ObjectMapper
import AlamofireImage

class AddNewMemberViewController: UIViewController {

    // MARK: - Variables & Constants
    
    
    
    @IBOutlet weak var firstNameTextField: VTUITextField!
    @IBOutlet weak var lastNameTextField: VTUITextField!
    @IBOutlet weak var genderTextField: VTUITextField!
    @IBOutlet weak var dateOfBirthTextField: VTUITextField!
    @IBOutlet weak var disabilityTextField: VTUITextField!
    
    @IBOutlet weak var continueButton: TradesMenButton!
    var isPhysicallyDisabled = 0
    
    
    
    var genders = ["38","39","40","41"]
    var disabilities = ["Normal","Mental disability", "Physical disablity"]
    let genderPicker = UIPickerView()
    let disabilityPicker = UIPickerView()
    
    var isUpdating = false
    
    var memberId = ""
    var firstName = ""
    var lastName = ""
    var age = 0
    var relation = ""
    var health = ""
    
    // MARK: - UIViewControllers Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        dateOfBirthTextField.relationTextField = true
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        setUpUIViewController()
        continueButton.setup()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

    }
    
    // MARK:- UIViewController Helper Methods
    
    func setUpUIViewController() {
        //setUPNavigationbar(title: "Sign Up", detail: "Tell us a little about yourself",viewController: self )
        ///setupLargeNavigationbar(title: "Add New Member".localized, detail: "", icon: nil)
        setUPNavigationbar(title: "Add Your Family Member & Fiends".localized, detail: "",longText: true, viewController: self)
        if isUpdating {
            continueButton.setTitle("UPDATE", for: .normal)
            addRightButton()
        } else {
            continueButton.setTitle("SAVE", for: .normal)
        }
        
        
        
        //genderTextField.setImageToRightView(image: #imageLiteral(resourceName: "arrow_down copy") ,width: 12.0, height: 12.0)
        //genderTextField.inputView = genderPicker
        //genderPicker.delegate = self
        
        
        disabilityTextField.setImageToRightView(image: #imageLiteral(resourceName: "arrow_down copy") ,width: 12.0, height: 12.0)
        disabilityTextField.inputView = disabilityPicker
        disabilityPicker.delegate = self
        disabilityPicker.dataSource = self
        genderTextField.isAgeTextField = true
        
        if isUpdating {
            
            firstNameTextField.text = firstName
            lastNameTextField.text = lastName
            genderTextField.text = String(describing: age)
            dateOfBirthTextField.text = relation
            disabilityTextField.text = health
        }
        
        
        
        
    }
    
    func addRightButton() {
        
        let saveBarButton = UIBarButtonItem(title: "Delete", style: .plain, target: self, action: #selector(self.deleteMember))
        saveBarButton.tintColor = UIColor.buttonPrimary()
        navigationItem.rightBarButtonItem = saveBarButton
        
    }
    
    @objc func deleteMember() {
        
        let deleteMemberViewController = DeleteMemberViewController()
        deleteMemberViewController.delegate = self
        deleteMemberViewController.modalPresentationStyle = .overCurrentContext
        self.present(deleteMemberViewController, animated: true, completion: nil)
    }
    
    func getDateFromatted(dateOfBirth:String) -> TimeInterval {
        let formattor = DateFormatter()
        formattor.dateFormat = "MM/d/yyyy"
        let date = formattor.date(from: dateOfBirth)
        let unix = date?.timeIntervalSince1970 ?? 0.0
        return unix
    }
    
    // MARK:- IBActions
    
    @IBAction func signInButtonTapped(_ sender: UIButton) {
        //if validate() {
            let signInViewController = SignInViewController()
            signInViewController.addCustomBackButton(isLargeNavigation: true)
            signInViewController.isSignUp = false
            signInViewController.navigationController?.setupAppThemeNavigationBar()
            
            self.navigationController?.pushViewController(signInViewController, animated: false)
        //}
    }
    
    @IBAction func continueButtonTapped(_ sender: TradesMenButton) {
        
        if !isValidInput() {
            return
        }
        
        if isUpdating {

            Utility.showLoading(viewController: self)
            
            APIClient.shared.updateNewMember(memberId: memberId,firstName: firstNameTextField.text!, lastName: lastNameTextField.text!, isPhysicallyDisabled: isPhysicallyDisabled, age: Int(genderTextField.text!) ?? 0,relation: dateOfBirthTextField.text!) { (result, error) in
                Utility.hideLoading(viewController: self)
                
                if error != nil {
                    error?.showErrorBelowNavigation(viewController: self)
                    
                } else {
                    
                    NSError.showErrorWithMessage(message: "New member updated successfully.".localized, viewController: self, type: .success)
                    
                    if let navController = self.navigationController {
                        navController.popViewController(animated: true)
                    }
                    
                }
            }
        } else {

            Utility.showLoading(viewController: self)
            
            APIClient.shared.addNewMember(firstName: firstNameTextField.text!, lastName: lastNameTextField.text!, isPhysicallyDisabled: isPhysicallyDisabled, age: Int(genderTextField.text!) ?? 0,relation: dateOfBirthTextField.text!) { (result, error) in
                Utility.hideLoading(viewController: self)
                
                if error != nil {
                    error?.showErrorBelowNavigation(viewController: self)
                    
                } else {
                    
                    NSError.showErrorWithMessage(message: "New member added successfully.".localized, viewController: self, type: .success)
                    
                    if let navController = self.navigationController {
                        navController.popViewController(animated: true)
                    }
                    
                }
            }
        }
        
    }
    
    
    func isValidInput() -> Bool {
        let capitalLetterRegEx  = ".*[A-Z]+.*"
        let texttest = NSPredicate(format:"SELF MATCHES %@", capitalLetterRegEx)
        /*
        if User.shared.profileImage.isEmpty {
            NSError.showErrorWithMessage(message: "Please upload profile image!".localized, viewController: self)
            return false
            
        } else*/ if firstNameTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true {
            NSError.showErrorWithMessage(message: "Enter first name!".localized, viewController: self)
            return false
            
        } else if lastNameTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true {
            NSError.showErrorWithMessage(message: "Enter last name!".localized, viewController: self)
            return false
            
        } else if dateOfBirthTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true {
            NSError.showErrorWithMessage(message: "Enter relation!".localized, viewController: self)
            return false
            
        }
        return true
    }
    
    // MARK:- Selectors
    
    @objc func addImagetapped(_ sender: UITapGestureRecognizer) {
        Utility.presentImagePicker(viewController: self)
    }
    
}

extension AddNewMemberViewController : UIPickerViewDelegate, UIPickerViewDataSource {
    
    // MARK: - UIPickerViewDelegate
    
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        ///return pickerView == self.disabilityPicker ? disabilities.count : genders.count
        return disabilities.count
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        ///if(pickerView == self.disabilityPicker) {
            

//            if disabilities[row] == "Normal" {
//                isPhysicallyDisabled = 0
//            } else if disabilities[row] == "Mental disability" {
//                isPhysicallyDisabled = 1
//            } else {
//                isPhysicallyDisabled = 2
//            }
            
            return disabilities[row]
        /*}else {
            genderTextField.text = genders[row]
            return genders[row]
        }*///
        
    }
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        if(pickerView == self.disabilityPicker) {
            if row == 0 {
                isPhysicallyDisabled = 0
            } else if row == 1 {
                isPhysicallyDisabled = 1
            } else {
                isPhysicallyDisabled = 2
            }
            disabilityTextField.text = disabilities[isPhysicallyDisabled]
        }
    }
}


extension AddNewMemberViewController: VTUITextFieldDelegate {
    
    
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        
        
        
    }
    
    
    
}

extension AddNewMemberViewController: deleteMemberDelegate {
    func didTappedDeleteButton() {
        Utility.showLoading(viewController: self)
        
        APIClient.shared.deleteMember(memberId: memberId) { (result, error) in
            Utility.hideLoading(viewController: self)
            
            if error != nil {
                error?.showErrorBelowNavigation(viewController: self)
                
            } else {
                
                self.dismiss(animated: true, completion: nil)
                
                if let navController = self.navigationController {
                    navController.popViewController(animated: true)
                }
                
            }

        }

    }
    
    
}
