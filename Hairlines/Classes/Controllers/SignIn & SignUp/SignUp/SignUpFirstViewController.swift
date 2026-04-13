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
import AWSS3
import IQKeyboardManagerSwift

class SignUpFirstViewController: UIViewController {
    
    // MARK: - Variables & Constants
    
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var addressHightConstraint: NSLayoutConstraint!
    @IBOutlet weak var signInButton: UIButton!
    @IBOutlet weak var uploadImageView: UIImageView!
    @IBOutlet weak var firstNameTextField: VTUITextField!
    @IBOutlet weak var lastNameTextField: VTUITextField!
    @IBOutlet weak var emailTextField: VTUITextField!
    @IBOutlet weak var referralCodeTextField: VTUITextField!
    @IBOutlet weak var termsTextView: UITextView!
    @IBOutlet weak var uploadImageButton: UIButton!
    @IBOutlet weak var continueButton: TradesMenButton!
    @IBOutlet weak var termsConditionButton: UIButton!
    @IBOutlet weak var permanentAddressTextField: VTUITextField!
    
    var termsDescription = ""
    var isFacebook = false
    var isApple = false
    var isPhysicallyDisabled = 0
    
    @IBOutlet weak var genderTextField: VTUITextField!
    @IBOutlet weak var dateOfBirthTextField: VTUITextField!
    @IBOutlet weak var disabilityTextField: VTUITextField!
    @IBOutlet weak var residanceNameTextField: VTUITextField!
    @IBOutlet weak var instituteTextField: VTUITextField!
    
    var genders = ["Male","Female"]
    var disabilities = ["None","Mental disability", "Physical disablity"]
    let genderPicker = UIPickerView()
    let datePicker = UIDatePicker()
    let disabilityPicker = UIPickerView()
    
    @IBOutlet weak var passwordTextField: VTUITextField!
    @IBOutlet weak var rePasswordTextField: VTUITextField!
    @IBOutlet weak var passwordView: UIView!
    @IBOutlet weak var rePasswordView: UIView!
    @IBOutlet weak var passwordVisibilityButton: UIButton!
    @IBOutlet weak var rePasswordVisibilityButton: UIButton!
    
    // MARK: - UIViewControllers Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        passwordTextField.isSecureTextEntry = true
        rePasswordTextField.isSecureTextEntry = true
        if UserDefaults.standard.bool(forKey: kSignupLocationSetting) == true {
            UserDefaults.standard.set(false, forKey: kSignupLocationSetting)
            User.shared.address = ""
        }
        APIClient.shared.getTermsConditionUpdate({ (res, err) in
            
            if err != nil {
                
            } else {
                
                if let termsData = Mapper<TermsCondition>().map(JSONObject: res) {
                    self.termsDescription = termsData.termAndConditionDescription
                }
            }
        })
        //passwordTextField.isPassword = true
        //rePasswordTextField.isConfirmPassword = true
        
        permanentAddressTextField.tintColor = UIColor.clear
        permanentAddressTextField.inputView = UIView()
        permanentAddressTextField.addTarget(self, action: #selector(textDidBeginEditing(sender:)), for: .editingDidBegin)
        emailTextField.isEmailValid = true
        
        //genderTextField.text = "Male"
        //dateOfBirthTextField.text = "3/1/2005"
        
        if isFacebook || isApple {
            
            if let url = URL(string: User.shared.profileImage) {
                uploadImageView.af_setImage(withURL: url)
            }
            
            firstNameTextField.text = User.shared.firstName
            lastNameTextField.text = User.shared.lastName
            emailTextField.text = User.shared.email
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if UserDefaults.standard.bool(forKey: kSignupLocationSetting) == true {
            
            self.permanentAddressTextField.text = User.shared.address//User.shared.permanentAddress
            
        }
        //
        setUpUIViewController()
        continueButton.setup()
        
        ///IQKeyboardManager.shared.enable = true
        //IQKeyboardManager.shared.enable = false
        
        //NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow), name: UIResponder.keyboardWillShowNotification, object: nil)
        //NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide), name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(true)
    }
    
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
    }
    
    
    
    // MARK:- UIViewController Helper Methods
    
    @objc func textDidBeginEditing(sender:UITextField) -> Void
    {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.view.endEditing(true)
            let controller = SetLocationViewController()
            controller.addCustomBackButton(isLargeNavigation: true)
            controller.isSignUp = true
            self.navigationController?.pushViewController(controller, animated: true)
        }
        
    }
    
    @objc func keyboardWillShow(notification: Notification) {
        
        if let keyboardSize = (notification.userInfo?[UIResponder.keyboardFrameBeginUserInfoKey] as? NSValue)?.cgRectValue {
            if self.view.frame.origin.y == 0{
                self.scrollView.frame.origin.y -= keyboardSize.height
            }
        }
    }
    
    @objc func keyboardWillHide(notification: Notification) {
        if let keyboardSize = (notification.userInfo?[UIResponder.keyboardFrameBeginUserInfoKey] as? NSValue)?.cgRectValue {
            if self.view.frame.origin.y != 0{
                self.scrollView.frame.origin.y += keyboardSize.height
            }
        }
    }
    
    func setUpUIViewController() {
        //setUPNavigationbar(title: "Sign Up", detail: "Tell us a little about yourself",viewController: self )
        ///setupLargeNavigationbar(title: "My Profile".localized, detail: "", icon: nil)
        setUPNavigationbar(title: "Create Account".localized, detail: "", viewController: self)
        cardView(textField: passwordTextField)
        cardView(textField: passwordView)
        cardView(textField: rePasswordTextField)
        cardView(textField: rePasswordView)
        rePasswordTextField.delegate = self
        passwordTextField.delegate = self
        ///permanentAddressTextField.textFieldDelegate = self
        ///firstNameTextField.textFieldDelegate = self
        ///lastNameTextField.textFieldDelegate = self
        ///genderTextField.textFieldDelegate = self
        ///dateOfBirthTextField.textFieldDelegate = self
        ///referralCodeTextField.textFieldDelegate = self
        ///passwordTextField.textFieldDelegate = self
        ///rePasswordTextField.textFieldDelegate = self
        ///emailTextField.textFieldDelegate = self
        
        
        let imageTapGesture = UITapGestureRecognizer(target: self, action: #selector(self.addImagetapped(_:)))
        uploadImageView.addGestureRecognizer(imageTapGesture)
        
//        if isFacebook || isApple {
//
//            if let url = URL(string: User.shared.profileImage) {
//                uploadImageView.af_setImage(withURL: url)
//            }
//
//            firstNameTextField.text = User.shared.firstName
//            lastNameTextField.text = User.shared.lastName
//            emailTextField.text = User.shared.email
//        }
        
        let colorStrings = ["Terms & Conditions.".localized]
        let links = [kTermsLink, kPrivicyPolicyLink]
        let text = "I've read & agree with".localized + " " + "Terms & Conditions.".localized
        
        let range = (text as NSString).range(of: colorStrings[0])
        //let range1 = (text as NSString).range(of: colorStrings[1])
        
        let attributedText = NSMutableAttributedString().attributedString(withText: text, color: UIColor.black, textColor: UIColor.placeholderInActive(), colorChnageString: nil, linkable: true, links: links, font: UIFont.appThemeMediumFontWithSize(14.0))
        
        attributedText.addAttributes( [.underlineStyle: NSUnderlineStyle.single.rawValue, .foregroundColor: UIColor.buttonPrimary()], range: range)
        //attributedText.addAttributes( [.underlineStyle: NSUnderlineStyle.single.rawValue, .foregroundColor: UIColor.black], range: range1)
        
        termsTextView.attributedText = attributedText
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(self.tapLabel(gesture:)))
        termsTextView.addGestureRecognizer(tap)
        
        genderTextField.setImageToRightView(image: #imageLiteral(resourceName: "arrow_down copy") ,width: 12.0, height: 12.0)
        genderTextField.inputView = genderPicker
        genderPicker.delegate = self
        dateOfBirthTextField.setImageToRightView(image: #imageLiteral(resourceName: "arrow_down copy") ,width: 12.0, height: 12.0)
        datePicker.datePickerMode = .date
        if #available(iOS 13.4, *) {
            datePicker.frame = CGRect(x: 0, y: 0, width: self.view.bounds.width, height: 250.0)
            datePicker.preferredDatePickerStyle = .wheels
        }
        if #available(iOS 13.4, *) {
            datePicker.preferredDatePickerStyle = .wheels
        } else {
            // Fallback on earlier versions
        }
        
        dateOfBirthTextField.inputView = datePicker
        datePicker.addTarget(self, action: #selector(dateChanged(_:)), for: .valueChanged)
        
        if let minimumAge = Calendar.current.date(byAdding: .year, value: -18, to: Date()) {
            datePicker.maximumDate = minimumAge // prevent furture date
        }
        disabilityTextField.setImageToRightView(image: #imageLiteral(resourceName: "arrow_down copy") ,width: 12.0, height: 12.0)
        disabilityTextField.inputView = disabilityPicker
        disabilityPicker.delegate = self
        passwordTextField.borderStyle = .none
       
        rePasswordTextField.borderStyle = .none
        
        permanentAddressTextField.setImageToRightView(image: #imageLiteral(resourceName: "arrow_right"), width: 14, height: 14)
        residanceNameTextField.isResidanceName = true
        instituteTextField.isInstitute = true
        firstNameTextField.isFirstName = true
        lastNameTextField.isLastName = true
        
        IQKeyboardManager.shared.toolbarConfiguration.previousNextDisplayMode = .alwaysHide
        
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
        
        Utility.showLoading(viewController: self)
        
        APIClient.shared.addBasicInfo(withEmail: emailTextField.text!, firstName: firstNameTextField.text!, lastName: lastNameTextField.text!, profileImageUrl: User.shared.profileImage, referralCode: referralCodeTextField.text ?? "", isPhysicallyDisabled: isPhysicallyDisabled, gender: genderTextField.text!,dateOfBirth: getDateFromatted(dateOfBirth: dateOfBirthTextField.text ?? "0.0"),password :passwordTextField.text!,residanceName: residanceNameTextField.text ?? "", instituteName: instituteTextField.text ?? "",residanceAddress:User.shared.address,residanceStreetAddress:User.shared.streetAddressLine1,residanceLatitude: User.shared.lastLocation.latitude, residanceLongitude:User.shared.lastLocation.longitude) { (result, error) in
            Utility.hideLoading(viewController: self)
            
            if error != nil {
                error?.showErrorBelowNavigation(viewController: self)
                
            } else {
                
                if let data = Mapper<Account>().map(JSONObject: result) {
                    Utility.saveUserDataInDefaults(data: data)
                    User.shared.isLoggedIn = true
                    UserDefaults.standard.set(true, forKey: kIsUserLoggedIn)
                    let thankYouViewController = ThankYouViewController()
                    thankYouViewController.addCustomBackButton()
                    
                    self.navigationController?.pushViewController(thankYouViewController, animated: true)
                }
                
            }
        }
    }
    
    @IBAction func uploadImageButtonTapped(_ sender: UIButton) {
        Utility.presentImagePicker(viewController: self)
    }
    
    
    @IBAction func termsConditionButtonTapped(_ sender: Any) {
        
        if termsConditionButton.tag == 0 {
            termsConditionButton.setBackgroundImage(#imageLiteral(resourceName: "checkbox_checked"), for: .normal)
            termsConditionButton.tag = 1
            
        } else {
            termsConditionButton.setBackgroundImage(#imageLiteral(resourceName: "checkbox"), for: .normal)
            termsConditionButton.tag = 0
        }
    }
    @objc func dateChanged(_ sender: UIDatePicker) {
        let components = Calendar.current.dateComponents([.year, .month, .day], from: sender.date)
        
        if let day = components.day, let month = components.month, let year = components.year {
            dateOfBirthTextField.text = "\(month)/\(day)/\(year)"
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
    
    func isValidInput() -> Bool {
        let capitalLetterRegEx  = ".*[A-Z]+.*"
        let texttest = NSPredicate(format:"SELF MATCHES %@", capitalLetterRegEx)
        
        if User.shared.profileImage.isEmpty {
            NSError.showErrorWithMessage(message: "Please upload profile image!".localized, viewController: self)
            return false
            
        } else if firstNameTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true {
            NSError.showErrorWithMessage(message: "Please enter first name!".localized, viewController: self)
            firstNameTextField.becomeFirstResponder()
            return false
            
            
        } else if lastNameTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true {
            NSError.showErrorWithMessage(message: "Please enter last name!".localized, viewController: self)
            lastNameTextField.becomeFirstResponder()
            return false
            
        }
        /*else if genderTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true {
            NSError.showErrorWithMessage(message: "Please select gender!".localized, viewController: self)
            genderTextField.becomeFirstResponder()
            return false
            
        } else if dateOfBirthTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true {
            NSError.showErrorWithMessage(message: "Please select date of birth!".localized, viewController: self)
            dateOfBirthTextField.becomeFirstResponder()
            return false
            
        }*/
        else if emailTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true {
            NSError.showErrorWithMessage(message: "Please enter email!".localized, viewController: self)
            //emailTextField.becomeFirstResponder()
            return false
            
        } else if texttest.evaluate(with: emailTextField.text!) {
            NSError.showErrorWithMessage(message: "Email should be in small letters!".localized, viewController: self)
            emailTextField.becomeFirstResponder()
            return false
            
        } else if disabilityTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true {
            NSError.showErrorWithMessage(message: "Please select category!".localized, viewController: self)
            disabilityTextField.becomeFirstResponder()
            return false
            
        } else if passwordTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true {
            NSError.showErrorWithMessage(message: "Please enter password!", viewController: self)
            passwordTextField.becomeFirstResponder()
            return false
            
        } else if rePasswordTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true {
            NSError.showErrorWithMessage(message: "Enter confirm password!", viewController: self)
            rePasswordTextField.becomeFirstResponder()
            return false
            
        } else if rePasswordTextField.text! != passwordTextField.text {
            NSError.showErrorWithMessage(message: "Password and confirm password shoud be same!", viewController: self)
            passwordTextField.becomeFirstResponder()
            return false
            
        } else if passwordTextField.text?.trimmingCharacters(in: .whitespaces).count ?? 0 < 8 {
            
            NSError.showErrorWithMessage(message: "Password must be atleast 8 characters!", viewController: self)
            passwordTextField.becomeFirstResponder()
            return false
        } else if rePasswordTextField.text?.trimmingCharacters(in: .whitespaces).count ?? 0 < 8 {
            
            NSError.showErrorWithMessage(message: "Password must be atleast 8 characters!", viewController: self)
            rePasswordTextField.becomeFirstResponder()
            return false
        } else if permanentAddressTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true {
            NSError.showErrorWithMessage(message: "Enter address!", viewController: self)
            //permanentAddressTextField.becomeFirstResponder()
            return false
            
        } else if permanentAddressTextField.text == "" {
            NSError.showErrorWithMessage(message: "Enter address!", viewController: self)
            //permanentAddressTextField.becomeFirstResponder()
            return false
            
        } else if permanentAddressTextField.text == " " {
            NSError.showErrorWithMessage(message: "Enter address!", viewController: self)
            //permanentAddressTextField.becomeFirstResponder()
            return false
            
        } else if termsConditionButton.tag != 1 {
            NSError.showErrorWithMessage(message: "Please accept terms & condition!".localized, viewController: self)
            return false
            
        }
        /*
         else if permanentAddressTextField.text == User.shared.address {
         NSError.showErrorWithMessage(message: "Enter address!", viewController: self)
         return false
         }*/
        return true
    }
    
    // MARK:- Selectors
    
    @objc func addImagetapped(_ sender: UITapGestureRecognizer) {
        Utility.presentImagePicker(viewController: self)
    }
    @objc func tapLabel(gesture: UITapGestureRecognizer) {
        let text = (termsTextView.text)!
        let termsRange = (text as NSString).range(of: "Terms & Conditions".localized)
        
        if gesture.didTapAttributedTextInLabel(label: termsTextView, inRange: termsRange) {
            let webViewController = WebViewController()
            webViewController.isTermsPolicy = false
            webViewController.link = kTermsLink
            webViewController.addCustomBackButton(isLargeNavigation: true)
            
            webViewController.htmlString = termsDescription
            webViewController.titleText = "Terms & Conditions".localized
            self.navigationController?.pushViewController(webViewController, animated: true)
            
        } else {
            print("Tapped none")
        }
    }
}

extension SignUpFirstViewController :UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    
    // MARK: - UIImagePickerController Delegate
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        
        if let pickedImage = info[UIImagePickerController.InfoKey.originalImage] as? UIImage {
            
            Utility.showLoading(viewController: self)
            
            APIClient.shared.uploadImage(image: pickedImage, type: .profileImage) { (success,imageUrl) in // Upload profile Image
                Utility.hideLoading(viewController: self)
                User.shared.profileImage = imageUrl
                
                if let url = URL(string: imageUrl) {
                    self.uploadImageView.setupActivityIndicator()
                    
                    let filter = self.uploadImageView.frame.size.width == 0 || self.uploadImageView.frame.size.height == 0 ? nil : AspectScaledToFillSizeFilter(size: self.uploadImageView.frame.size)
                    
                    let secturedURL = AWSService().getPreSignedURL(S3DownloadKeyName: String(describing: url).replacingOccurrences(of: kS3Prefix, with: ""))
                    
                    
                    
                    self.uploadImageView.af_setImage(withURL: URL(string: secturedURL)!, placeholderImage: nil, filter: filter, progress: nil, progressQueue: DispatchQueue.main, imageTransition: .crossDissolve(0.5), runImageTransitionIfCached: false) { (image) in
                        
                        
                        
                        self.uploadImageView.stopActivityIndicator()
                    }
                }
            }
        }
        dismiss(animated: true, completion: nil)
    }
}

extension UITapGestureRecognizer {
    
    func didTapAttributedTextInLabel(label: UITextView, inRange targetRange: NSRange) -> Bool {
        // Create instances of NSLayoutManager, NSTextContainer and NSTextStorage
        let layoutManager = NSLayoutManager()
        let textContainer = NSTextContainer(size: CGSize.zero)
        let textStorage = NSTextStorage(attributedString: label.attributedText!)
        
        // Configure layoutManager and textStorage
        layoutManager.addTextContainer(textContainer)
        textStorage.addLayoutManager(layoutManager)
        
        // Configure textContainer
        textContainer.lineFragmentPadding = 0.0
        let labelSize = label.bounds.size
        textContainer.size = labelSize
        
        // Find the tapped character location and compare it to the specified range
        let locationOfTouchInLabel = self.location(in: label)
        let textBoundingBox = layoutManager.usedRect(for: textContainer)
        
        let textContainerOffset = CGPoint(x: (labelSize.width - textBoundingBox.size.width) * 0.5 - textBoundingBox.origin.x, y: (labelSize.height - textBoundingBox.size.height) * 0.5 - textBoundingBox.origin.y)
        let locationOfTouchInTextContainer = CGPoint(x:locationOfTouchInLabel.x - textContainerOffset.x, y:
                                                        locationOfTouchInLabel.y - textContainerOffset.y);
        let indexOfCharacter = layoutManager.characterIndex(for: locationOfTouchInTextContainer, in: textContainer, fractionOfDistanceBetweenInsertionPoints: nil)
        
        return NSLocationInRange(indexOfCharacter, targetRange)
    }
}

extension SignUpFirstViewController : UIPickerViewDelegate, UIPickerViewDataSource {
    
    // MARK: - UIPickerViewDelegate
    
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return pickerView == self.disabilityPicker ? disabilities.count : genders.count
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        if(pickerView == self.disabilityPicker) {
            
            
            if disabilities[row] == "None" {
                isPhysicallyDisabled = 0
            } else if disabilities[row] == "Mental disability" {
                isPhysicallyDisabled = 1
            } else {
                isPhysicallyDisabled = 2
            }
            
            return disabilities[row]
        } else {
          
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
            disabilityTextField.text = disabilities[row]
        } else {
            genderTextField.text = genders[row]
        }
    }
}

extension SignUpFirstViewController: VTUITextFieldDelegate, UITextFieldDelegate {
    
    func textFieldShouldBeginEditing(_ textField: UITextField) {
        //self.view.endEditing(true)
        //textField.becomeFirstResponder()
    }
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        var newString = ""
        
        if string == "" {
            newString = (textField.text ?? "" )
            newString.removeLast()
        } else {
           newString = (textField.text ?? "") + string
        }
       
        if textField == rePasswordTextField {
            
            if newString != passwordTextField.text {
                self.rePasswordTextField.errorMessage = "Password not matched"
            } else {
                self.rePasswordTextField.errorMessage = nil
            }
        } else if textField == passwordTextField {
            if rePasswordTextField.text ==  "" {
                //return true
            } else {
                if newString != rePasswordTextField.text {
                    self.rePasswordTextField.errorMessage = "Password not matched"
                } else {
                    self.rePasswordTextField.errorMessage = nil
                }
            }
        }
        return true
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        //self.scrollView.isScrollEnabled = true
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        //self.scrollView.isScrollEnabled = false
        
        if textField == permanentAddressTextField {
            let controller = SetLocationViewController()
            controller.addCustomBackButton(isLargeNavigation: true)
            controller.isSignUp = true
            self.navigationController?.pushViewController(controller, animated: true)
            textField.resignFirstResponder()
        } else if textField == firstNameTextField || textField == lastNameTextField || textField == genderTextField || textField == dateOfBirthTextField {
            //IQKeyboardManager.shared.enable = false
            //NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow), name: UIResponder.keyboardWillShowNotification, object: nil)
            //NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide), name: UIResponder.keyboardWillHideNotification, object: nil)
        } else {
            //IQKeyboardManager.shared.enable = true
            //NotificationCenter.default.removeObserver(self)
        }
    }
}
