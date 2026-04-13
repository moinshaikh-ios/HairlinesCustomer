//
//  MyProfileViewController.swift
//  TradesMen Worker
//
//  Created by Umer mac on 16/01/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit
import ObjectMapper
import AWSS3
import IQKeyboardManagerSwift

class MyProfileViewController: UIViewController {

    //MARK:- Variables & Constants
    @IBOutlet weak var tableView: UITableView!
    
    let profileTableViewCell = ProfileTableViewCell.instanceFromNib()
    var dataSource = Mapper<MyProfile>().map(JSON: [:])!
    
    var isPhysicallyDisabled = 0
    var genders = ["Male","Female"]
    var disabilities = ["None","Mental disability", "Physical disablity"]
    let genderPicker = UIPickerView()
    let datePicker = UIDatePicker()
    let disabilityPicker = UIPickerView()
    var dateFormatter = DateFormatter()
    var isFromAdree = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        SetUPUIViewController()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        ///self.setupLargeNavigationbar(title: "Manage Account".localized, detail: "", icon: nil, imageUrl: nil, rightSpace: 80)
        
        setUPNavigationbar(title: "Profile".localized, detail: "", viewController: self)
        profileTableViewCell.passwordTextField.textColor = #colorLiteral(red: 0.1333333333, green: 0.1764705882, blue: 0.3882352941, alpha: 1)
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        UserDefaults.standard.set(false, forKey: kIsLocationSet)
    }
    func SetUPUIViewController() {
        
        addRightButton()
        let imageTapGesture = UITapGestureRecognizer(target: self, action: #selector(self.addImagetapped(_:)))
        profileTableViewCell.profileImageView.addGestureRecognizer(imageTapGesture)
        
        cardView(textField: profileTableViewCell.passwordTextField)
        cardView(textField: profileTableViewCell.passwordView)
        
        profileTableViewCell.permanentAddressTextField.textFieldDelegate = self
        profileTableViewCell.genderTextField.setImageToRightView(image: #imageLiteral(resourceName: "arrow_down copy") ,width: 12.0, height: 12.0)
        profileTableViewCell.genderTextField.inputView = genderPicker
        genderPicker.delegate = self
        
        profileTableViewCell.dateOfBirthTextField.setImageToRightView(image: #imageLiteral(resourceName: "arrow_down copy") ,width: 12.0, height: 12.0)
        datePicker.datePickerMode = .date
        profileTableViewCell.dateOfBirthTextField.inputView = datePicker
        datePicker.addTarget(self, action: #selector(dateChanged(_:)), for: .valueChanged)
        if let minimumAge = Calendar.current.date(byAdding: .year, value: -18, to: Date()) {
            datePicker.maximumDate = minimumAge // prevent furture date
        }
        
        if #available(iOS 13.4, *) {
            datePicker.preferredDatePickerStyle = .wheels
        } else {
            // Fallback on earlier versions
        }
        
        profileTableViewCell.disabilityTextField.setImageToRightView(image: #imageLiteral(resourceName: "arrow_down copy") ,width: 12.0, height: 12.0)
        
        profileTableViewCell.disabilityTextField.inputView = disabilityPicker
        disabilityPicker.delegate = self
        
        profileTableViewCell.profileImageButton.addTarget(self, action: #selector(uploadImageButtonTapped(_:)), for: .touchUpInside)
        
        
        profileTableViewCell.passwordTextField.borderStyle = .none
        profileTableViewCell.passwordTextField.text = "Change Password"
        profileTableViewCell.passwordTextField.textColor = #colorLiteral(red: 0.1333333333, green: 0.1764705882, blue: 0.3882352941, alpha: 1)
        profileTableViewCell.passwordTextField.textFieldDelegate = self
        ///profileTableViewCell.permanentAddressTextField.text = User.shared.address//User.shared.permanentAddress
        dateFormatter.dateFormat = "MMM d, yyyy"
        
        profileTableViewCell.residanceNameTextField.isResidanceName = true
        profileTableViewCell.instituteNameTextField.isInstitute = true
        profileTableViewCell.firstNameTextField.isFirstName = true
        profileTableViewCell.lastNameTextField.isLastName = true
        
        IQKeyboardManager.shared.toolbarConfiguration.previousNextDisplayMode = .alwaysHide
        
        loadData()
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
    
    func getDateFromatted(dateOfBirth:String) -> TimeInterval {
        let formattor = DateFormatter()
        formattor.dateFormat = "MM/d/yyyy"
        let date = formattor.date(from: dateOfBirth)
        let unix = date?.timeIntervalSince1970 ?? 0.0
        return unix
    }
    
    
    @objc func uploadImageButtonTapped(_ sender: UIButton) {
        Utility.presentImagePicker(viewController: self)
    }
    
    @objc func dateChanged(_ sender: UIDatePicker) {
        let components = Calendar.current.dateComponents([.year, .month, .day], from: sender.date)
        
        if let day = components.day, let month = components.month, let year = components.year {
            profileTableViewCell.dateOfBirthTextField.text = "\(month)/\(day)/\(year)"
        }
    }
    
    
    
    func addRightButton() {
        
        let saveBarButton = UIBarButtonItem(title: "Save", style: .plain, target: self, action: #selector(self.saveBio))
        saveBarButton.tintColor = .black
        navigationItem.rightBarButtonItem = saveBarButton
        
    }
    
    // MARK:- Selectors
    
    @objc func addImagetapped(_ sender: UITapGestureRecognizer) {
        Utility.presentImagePicker(viewController: self)
    }
    
    @objc func saveBio() {
        
        if !isValidInput() {
            return
        }
        
        Utility.showLoading(viewController: self)
        
        APIClient.shared.updateUserProfile(firstName: profileTableViewCell.firstNameTextField.text!, lastName: profileTableViewCell.lastNameTextField.text!, profileImageUrl: dataSource.profileImage, isPhysicallyDisabled: isPhysicallyDisabled,
        gender: profileTableViewCell.genderTextField.text!,
        dateOfBirth: getDateFromatted(dateOfBirth: profileTableViewCell.dateOfBirthTextField.text ?? "0.0"),
        residanceName: profileTableViewCell.residanceNameTextField.text ?? "",
        instituteName: profileTableViewCell.instituteNameTextField.text ?? "",
        residanceAddress: User.shared.address,
        residanceStreetAddress: User.shared.streetAddressLine1,
        residanceLatitude: User.shared.lastLocation.latitude,
                                           residanceLongitude: User.shared.lastLocation.longitude,email: profileTableViewCell.emailTextField.text ?? "") { (result, error) in
            Utility.hideLoading(viewController: self)
            
            if error == nil {
                
                NSError.showErrorWithMessage(message: "Your profile has been updated successfully.", viewController: self, type: .success)
                User.shared.firstName = self.profileTableViewCell.firstNameTextField.text!
                User.shared.lastName = self.profileTableViewCell.lastNameTextField.text!
                User.shared.profileImage = self.dataSource.profileImage
                self.loadData()
            } else {
                //NSError.showErrorWithMessage(message: "Enter valid data!", viewController: self, type: .error)
                error?.showErrorBelowNavigation(viewController: self)
            }
        }
    }
    
    func loadData() {
        
        dataSource.getUserProfile(viewController: self) { (result, error) in

            if error == nil {
                self.dataSource = result

                let secturedURL = AWSService().getPreSignedURL(S3DownloadKeyName: self.dataSource.profileImage.replacingOccurrences(of: kS3Prefix, with: ""))
                
                if let url = URL(string: secturedURL) {
                    self.profileTableViewCell.profileImageView.af_setImage(withURL: url)
                }

                //self.profileTableViewCell.userNameLabel.text = result.name
                self.profileTableViewCell.firstNameTextField.text = result.firstName
                self.profileTableViewCell.lastNameTextField.text = result.lastName
                self.profileTableViewCell.emailTextField.text = result.email
                self.profileTableViewCell.phoneNumberTextField.text = "\(result.phonePreFix) \(result.phoneNumber)"
                self.profileTableViewCell.ratingView.settings.fillMode = .precise
                self.profileTableViewCell.ratingView.rating = Double(result.avgRating)
                self.profileTableViewCell.averageRating.text = "\(result.avgRating)"
                self.profileTableViewCell.genderTextField.text = result.gender
                self.profileTableViewCell.dateOfBirthTextField.text = result.dateOfBirth.timeStringFromUnixTime(dateFormatter: self.dateFormatter)
                self.profileTableViewCell.residanceNameTextField.text = result.residanceName
                self.profileTableViewCell.instituteNameTextField.text = result.instituteName
                
                
        
                if self.isFromAdree {
                    self.profileTableViewCell.permanentAddressTextField.text = User.shared.address
                } else {
                    self.profileTableViewCell.permanentAddressTextField.text = result.residanceAddress.primaryAddress
                    
                }
                
                self.isPhysicallyDisabled = result.isPhysicallyDisabled
                if self.isPhysicallyDisabled == 0 {
                    self.profileTableViewCell.disabilityTextField.text = "None"
                } else if self.isPhysicallyDisabled == 1 {
                    self.profileTableViewCell.disabilityTextField.text = "Mental disability"
                } else {
                    self.profileTableViewCell.disabilityTextField.text = "Physical disability"
                }
                self.tableView.scrollToTop()
                self.tableView.reloadData()
            }
        }
    }
    
    
    @IBAction func deleteAccount(_ sender: UIButton) {
        
        let alert = UIAlertController(title: "Are you sure ?".localized, message: "you want to delete your account, it will delete your account and all related data.!".localized, preferredStyle: .alert)

        let cancelAction = UIAlertAction(title: "Cancel".localized, style: .cancel, handler: nil)

        let deleteAction = UIAlertAction(title: "Delete".localized, style: .destructive) { _ in
             // Todo Delete
                Utility.showLoading(viewController: self)
                APIClient.shared.deleteAccount { result, error in
                    Utility.hideLoading(viewController: self)
                    if error == nil {
                        Utility.clearUser()
                        Utility.setupLoginAsRootViewController()
                    }
                }
            }

            //Add the actions to the alert controller
            alert.addAction(cancelAction)
            alert.addAction(deleteAction)

            //Present the alert controller
            present(alert, animated: true, completion: nil)
        
    }
    
    
    
    func isValidInput() -> Bool {
        let capitalLetterRegEx  = ".*[A-Z]+.*"
        let texttest = NSPredicate(format:"SELF MATCHES %@", capitalLetterRegEx)
        
        if profileTableViewCell.firstNameTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true {
            NSError.showErrorWithMessage(message: "Please enter first name!".localized, viewController: self)
            profileTableViewCell.firstNameTextField.becomeFirstResponder()
            return false
            
        } else if profileTableViewCell.lastNameTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true {
            NSError.showErrorWithMessage(message: "Please enter last name!".localized, viewController: self)
            profileTableViewCell.lastNameTextField.becomeFirstResponder()
            return false
            
        } else if profileTableViewCell.emailTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true {
            NSError.showErrorWithMessage(message: "Please enter email!".localized, viewController: self)
            profileTableViewCell.emailTextField.becomeFirstResponder()
            return false
            
        } else if texttest.evaluate(with: profileTableViewCell.emailTextField.text!) {
            NSError.showErrorWithMessage(message: "Email should be in small letters!".localized, viewController: self)
            profileTableViewCell.emailTextField.becomeFirstResponder()
            return false
            
        } else if profileTableViewCell.permanentAddressTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true {
            NSError.showErrorWithMessage(message: "Enter address!", viewController: self)
            //profileTableViewCell.permanentAddressTextField.becomeFirstResponder()
            return false
            
        } else if profileTableViewCell.permanentAddressTextField.text == "" {
            NSError.showErrorWithMessage(message: "Enter address!", viewController: self)
            //profileTableViewCell.permanentAddressTextField.becomeFirstResponder()
            return false
            
        } else if profileTableViewCell.permanentAddressTextField.text == " " {
            NSError.showErrorWithMessage(message: "Enter address!", viewController: self)
            //profileTableViewCell.permanentAddressTextField.becomeFirstResponder()
            return false
        }
        return true
    }
}

extension MyProfileViewController: UITableViewDataSource, UITableViewDelegate {
    
    //MARK:- UITableViewDataSource
    
    func numberOfSections(in tableView: UITableView) -> Int {
        //return dataSource.ratingAndReview.count > 0 ? 2 : 1
        return 2
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        if section == 0 {
            return 1
        } else {
            ///return dataSource.ratingAndReview.count >= 2 ? 3 : 1
            let ratingCellCount = (dataSource.ratingAndReview.count > 0 && dataSource.ratingAndReview.count <= 2) ? (dataSource.ratingAndReview.count + 1) : 3
            return dataSource.ratingAndReview.count != 0 ? ratingCellCount : 1
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        if indexPath.section == 0 {
            return profileTableViewCell
            
        } else {
            
            if indexPath.row == tableView.numberOfRows(inSection: 1) - 1  {
                
                if dataSource.ratingAndReview.count > 0 {
                    let cell = ProductSectionHeaderTableViewCell.sectionHeaderCellForTableView(tableView: tableView)
                    cell.sectionTitleLable.isHidden = true
                    cell.viewAllButton.isHidden = false
                    cell.delegate = self
                    return cell
                    
                } else {
                    let cell = EmptyRatingTableViewCell.sectionHeaderCellForTableView(tableView: tableView)
                    return cell
                }
                
            } else {
                let cell = HelpMateRatingsTableViewCell.cellForTableView(tableView: tableView, atIndexPath: indexPath)
                let rating = dataSource.ratingAndReview[indexPath.row]
                
                let secturedURL = AWSService().getPreSignedURL(S3DownloadKeyName: rating.profileImage.replacingOccurrences(of: kS3Prefix, with: ""))
                
                if let url = URL(string: secturedURL) {
                    cell.profileImageView.af_setImage(withURL: url)
                }
                
                cell.userNameLabel.text = rating.name
                cell.ratingView.settings.fillMode = .precise
                cell.ratingView.rating = Double(rating.rating)
                cell.ratingLabel.text = String(format: "%.2f", rating.rating)
                cell.reviewLabel.text = rating.review
                return cell
            }
        }
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return section == 0 ? 0.0 : 50.0
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        
        if section == 0 {
            return UIView()
            
        } else {
            
            if dataSource.ratingAndReview.count > 0 {
                let cell = ProductSectionHeaderTableViewCell.sectionHeaderCellForTableView(tableView: tableView)
                cell.viewAllButton.isHidden = true
                cell.sectionTitleLable.isHidden = false
                
                return cell
            } else {
                let cell = ProductSectionHeaderTableViewCell.sectionHeaderCellForTableView(tableView: tableView)
                cell.viewAllButton.isHidden = true
                cell.sectionTitleLable.isHidden = false
                return cell
            }
        }
    }
}

extension MyProfileViewController : ProductSectionHeaderTableViewCellDelegate {
    
    func viewAllButtonTapped(_ sender: UIButton) {
        let allRatingsViewController = AllRAtingsViewController()
        allRatingsViewController.addCustomBackButton(isLargeNavigation: true)
        self.navigationController?.pushViewController(allRatingsViewController, animated: true)
    }
}

extension MyProfileViewController :UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    
    // MARK: - UIImagePickerController Delegate
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let pickedImage = info[UIImagePickerController.InfoKey.originalImage] as? UIImage {
            
            Utility.showLoading(viewController: self)
            
            APIClient.shared.uploadImage(image: pickedImage, type: .profileImage) { (success,imageUrl) in // Upload profile Image
                Utility.hideLoading(viewController: self)
                self.profileTableViewCell.profileImageView.image = pickedImage
                self.dataSource.profileImage = imageUrl
            }
        }
        dismiss(animated: true, completion: nil)
    }
}

extension MyProfileViewController : UIPickerViewDelegate, UIPickerViewDataSource {
    
    // MARK: - UIPickerViewDelegate
    
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return pickerView == self.disabilityPicker ? disabilities.count : genders.count
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        
        if(pickerView == self.disabilityPicker) {
            profileTableViewCell.disabilityTextField.text = disabilities[row]

            if disabilities[row] == "None" {
                isPhysicallyDisabled = 0
                
            } else if disabilities[row] == "Mental disability" {
                isPhysicallyDisabled = 1
                
            } else {
                isPhysicallyDisabled = 2
            }
            return disabilities[row]
            
        } else {
            profileTableViewCell.genderTextField.text = genders[row]
            return genders[row]
        }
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
        }
    }
}
extension MyProfileViewController:SetLocationViewControllerDelegate {
    func didSelectPickUpLocation(address: String) {
        
    }
    
    func didSelectPDropOffLocation(address: String) {
        
    }
    
    func updateView() {
        self.isFromAdree = true
//        viewWillAppear(false)
        self.loadData()
    }
    
    
}

extension MyProfileViewController: VTUITextFieldDelegate {
    
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        
        self.view.endEditing(true)
        
        if textField == profileTableViewCell.permanentAddressTextField {
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                let controller = SetLocationViewController()
                controller.addCustomBackButton(isLargeNavigation: true)
                controller.isSignUp = false
                
                controller.delegate = self
                self.navigationController?.pushViewController(controller, animated: true)
                
            }
            return false
            
        } else if textField == profileTableViewCell.passwordTextField {
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            let controller = NewPasswordViewController()
            controller.addCustomBackButton(isLargeNavigation: true)
            controller.isSignUp = true
            self.navigationController?.pushViewController(controller, animated: true)
            }
            return false
        }
        return true
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {

    }
}
