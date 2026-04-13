//
//  AddressDetailsViewController.swift
//  Boon4Screens
//
//  Created by Umair Afzal on 23/09/2018.
//  Copyright © 2018 Umair Afzal. All rights reserved.
//

import UIKit
import ContactsUI
import ObjectMapper
import CoreLocation

protocol AddressDetailsViewControllerDelegate {
    func didUpdateAddress()
}

class AddressDetailsViewController: UIViewController {

    // MARK: - IBOutlets & Variables

    @IBOutlet weak var completeAddressLabel: UILabel!
    
    @IBOutlet weak var addressTetField: Boon4TextField!
    @IBOutlet weak var secondAddressTextField: Boon4TextField!
    //@IBOutlet weak var thirdTextFeild: Boon4TextField!

    @IBOutlet weak var confirmButton: TradesMenButton!
    var delegate:AddressDetailsViewControllerDelegate?

    
    var address = ""
    var line1 = ""
    var line2 = ""
    var isServiceAddress = false
    var isHomeAddress = false
    var isWorkAddress = false
    var isFromJobDetail = false
    var lat = 0.0
    var long = 0.0
    var state = ""
    var country = ""
    var city = ""
    var addressModel = Mapper<NewAddress>().map(JSONObject: [:])!
    
    // MARK: - UIViewController Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupViewControllerUI()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        self.navigationController?.isNavigationBarHidden = false
        //self.title = "Address"
        
        ///self.setupLargeNavigationbar(title: "Address".localized, detail: "", icon: nil)
        setUPNavigationbar(title: "Address".localized, detail: "", viewController: self)
        if isHomeAddress {
            ///self.setupLargeNavigationbar(title: "Address".localized, detail: "", icon: nil)
            setUPNavigationbar(title: "Address".localized, detail: "", viewController: self)
        } else if isWorkAddress {
            ///self.setupLargeNavigationbar(title: "Address".localized, detail: "", icon: nil)
            setUPNavigationbar(title: "Address".localized, detail: "", viewController: self)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
    }
    
    // MARK: - UIViewController Methods
    
    func setupViewControllerUI() {
        
        addressTetField.text = address
        secondAddressTextField.text = line1
        //thirdTextFeild.text = line2
        addressModel.city = city
        addressModel.state = state
        addressModel.country = country
        addressModel.latitude = lat
        addressModel.longitude = long
    }
    
    // MARK: - IBActions
    
    @IBAction func confirmButtonTapped(_ sender: Any) {
        hideErrorView()
        
        if (addressTetField.text?.isEmpty)! {
            
            addressTetField.showErrorView(errorMessage: "Please enter primary address".localized)
            confirmButton.shake()
            addressTetField.becomeFirstResponder()
            return
            
        } else if (secondAddressTextField.text?.isEmpty)! {
            secondAddressTextField.showErrorView(errorMessage: "Please enter address line".localized)
            confirmButton.shake()
            secondAddressTextField.becomeFirstResponder()
            return

        }
        
        if isHomeAddress || isWorkAddress {
            addressModel.primaryAddress = addressTetField.text!
            addressModel.streetAddressLine1 = secondAddressTextField.text ?? ""
            //addressModel.streetAddressLine2 = thirdTextFeild.text ?? ""
            addressModel.type = isHomeAddress ? 1: 2
            
            
            addressModel.addAddress(viewController: self, address: addressModel) { (result, error) in
                
                if error == nil {
                    self.goBack()
                }
            }
            
        } else {
            
            
            
            User.shared.country = country
            User.shared.city = city
            User.shared.state = state
            User.shared.address = address
            User.shared.lastLocation = CLLocationCoordinate2D(latitude: lat, longitude: long)
            User.shared.streetAddressLine1 = self.secondAddressTextField.text ?? ""
            //User.shared.streetAddressLine2 = self.thirdTextFeild.text ?? ""
            UserDefaults.standard.set(true, forKey: kSignupLocationSetting)
            
            
            ///
            /*
            addressModel.primaryAddress = addressTetField.text!
            addressModel.streetAddressLine1 = secondAddressTextField.text ?? ""
            //addressModel.streetAddressLine2 = thirdTextFeild.text ?? ""
            addressModel.type = 3
            
            
            addressModel.addAddress(viewController: self, address: addressModel) { (result, error) in
                
                if error == nil {
                    self.goBack()
                }
            }
            */
            ///
            
            
            if isFromJobDetail {
                CreateJob.shared().country = country
                CreateJob.shared().city = city
                CreateJob.shared().state = state
                CreateJob.shared().primaryAddress = address
                CreateJob.shared().latitude = lat
                CreateJob.shared().longitude = long
                CreateJob.shared().streetAddressLine1 = self.secondAddressTextField.text ?? ""
                //CreateJob.shared().streetAddressLine2 = self.thirdTextFeild.text ?? ""
            }
            goBack()
        }
    }
    
    func hideErrorView() {
        addressTetField.hideErrorView()
        secondAddressTextField.hideErrorView()
        //thirdTextFeild.hideErrorView()

    }
    
    func goBack() {
        
        UserDefaults.standard.set(true, forKey: kIsLocationSet)
        
        if isFromJobDetail {
            CreateJob.shared().shouldReloadWorkerList = true
            //self.navigationController?.dismiss(animated: true, completion: nil)
            self.navigationController?.popViewController(animated: true)
            //self.navigationController?.popTo(viewController: SuggestedMoversViewController.self)
            
        } else {
            
            if isServiceAddress {
                //self.navigationController?.popTo(viewController: CategoriesViewController.self)
                 //self.navigationController?.dismiss(animated: true, completion: nil)
                self.navigationController?.popViewController(animated: true)
            } else {
                self.navigationController?.popViewController(animated: true)
                delegate?.didUpdateAddress()
            }
            
        }
    }
}
