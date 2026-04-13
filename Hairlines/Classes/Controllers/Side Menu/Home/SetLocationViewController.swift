//
//  SetLocationViewController.swift
//  Boon4Screens
//
//  Created by Umair Afzal on 23/09/2018.
//  Copyright © 2018 Umair Afzal. All rights reserved.
//

import UIKit
import GooglePlaces
import ObjectMapper
import CoreLocation

protocol SetLocationViewControllerDelegate {
    func didSelectPickUpLocation(address: String)
    func didSelectPDropOffLocation(address: String)
    func updateView()
}

class
SetLocationViewController: UIViewController, Boon4TextFieldDelegate {

    // MARK: - IBOutlets & Variables
    
    @IBOutlet weak var addressTextField: Boon4TextField!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var nextButton: TradesMenButton!
    @IBOutlet weak var locationStackView: UIStackView!
    
    var delegate: SetLocationViewControllerDelegate?
    var isServiceAddress = false
    var isHomeAddress = false
    var isWorkAddress = false
    var isFromJobDetail = false
    var isSearching = false
    
    var addressArray = [String]()
    var addressIdArray = [String]()
    var latitudeArray = [String]()
    var longitudeArray = [String]()
    var fetcher: GMSAutocompleteFetcher?
    var dataSource = Mapper<AddressList>().map(JSONObject: [:])!
    var currentLocText = "Use Current Location".localized
    var setLocOnMapText = "Set Location on Map".localized
    var isSignUp = false
    var locationManager = CLLocationManager()
    
    var getBackToSuggestedBarbers = false
    
    // MARK: - UIViewController Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        if !isSignUp {
            loadData()
        }
        setupViewController()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        self.navigationController?.isNavigationBarHidden = true
        
        ///self.setupLargeNavigationbar(title: "Service Address".localized, detail: "", icon: nil)
        setUPNavigationbar(title: "Service Address".localized, detail: "", viewController: self)
        if isHomeAddress {
            ///self.setupLargeNavigationbar(title: "Home Address".localized, detail: "", icon: nil)
            setUPNavigationbar(title: "Home Address".localized, detail: "", viewController: self)
        } else if isWorkAddress {
            ///self.setupLargeNavigationbar(title: "Work Address".localized, detail: "", icon: nil)
            setUPNavigationbar(title: "Work Address".localized, detail: "", viewController: self)
        }
    }
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        self.navigationController?.isNavigationBarHidden = false
    }
    
    func loadData() {
        
        dataSource.loadData(viewController: self) { (result, error) in
            print(result as Any)
            if error == nil {
                
                self.dataSource = result
                self.tableView.reloadData()
            }
        }
    }
    
    func setupViewController() {

        addressTextField.textFieldDelegate = self
        addressTextField.addTarget(self, action: #selector(textFieldDidChange(textField:)), for: .editingChanged)
        
        if isServiceAddress {
            addressTextField.placeholder = "Type a city or area...".localized
            
        } else if isHomeAddress {
            addressTextField.placeholder = "Enter home address".localized
            
        } else if isWorkAddress {
            addressTextField.placeholder = "Enter work address".localized
        }
        
        // Set up the autocomplete filter.
        let filter = GMSAutocompleteFilter()
        
        //let neBoundsCorner = CLLocationCoordinate2D(latitude: -33.843366, longitude: 151.134002)
        //let swBoundsCorner = CLLocationCoordinate2D(latitude: -33.875725, longitude: 151.200349)
        //_ = GMSCoordinateBounds(coordinate: neBoundsCorner, coordinate: swBoundsCorner)
        filter.country = "US"
        //filter.country = User.shared.countryCode
        
        // Create the fetcher.
        fetcher = GMSAutocompleteFetcher(bounds: nil, filter: filter)
        fetcher?.delegate = self
    
        addressTextField?.autoresizingMask = .flexibleWidth
    
        locationStackView.addBackground(color: #colorLiteral(red: 0.9254901961, green: 0.9254901961, blue: 0.9254901961, alpha: 1))
        
        
        let placeholderColor = #colorLiteral(red: 0.1960784314, green: 0.1921568627, blue: 0.2117647059, alpha: 1)
        addressTextField.attributedPlaceholder = NSAttributedString(string: addressTextField.placeholder!, attributes: [NSAttributedString.Key.foregroundColor : placeholderColor])

        
    }
    
    // MARK: - Selectors
    
    @objc func editButtonTapped(button : UIButton) {
        
        if button.tag == 1 {
            
            isHomeAddress = true
            isWorkAddress = false
            isServiceAddress = false
            viewWillAppear(false)
            setupViewController()
            addressTextField.becomeFirstResponder()
            
        } else if button.tag == 2 {
            isHomeAddress = false
            isWorkAddress = true
            isServiceAddress = false
            viewWillAppear(false)
            setupViewController()
            addressTextField.becomeFirstResponder()
        }
    }
    
    // MARK: - Boon4TextFieldDelegate
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        isSearching = false
        tableView.reloadData()
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        isSearching = true
        tableView.reloadData()
    }
    
    // MARK: - IBActions
    
    @IBAction func nextButtonTapped(_ sender: Any) {
        
    }
    @IBAction func crossTxtFieldButtonTapped(_ sender: Any) {
        addressTextField.text = ""
        self.addressArray = []
        addressArray.removeAll()
        addressIdArray.removeAll()
        latitudeArray.removeAll()
        longitudeArray.removeAll()
        isSearching = false
        tableView.reloadData()
    }
    
    @IBAction func crossButtonTapped(_ sender: Any) {
        //self.dismiss(animated: true, completion: nil)
        self.delegate?.updateView()
        if let navController = self.navigationController {
            
            if getBackToSuggestedBarbers {
                CameFromJobFlowAndCrossButtonTapped()
            } else {
                
                navController.popViewController(animated: true)
            }
        }
    }
    
    // MARK: - Selectors
    
    @objc func textFieldDidChange(textField: UITextField) {
        
        if (textField.text?.count)! > 0 {
            fetcher?.sourceTextHasChanged(textField.text!)
            isSearching = true///
            
        } else if textField.text?.count == 0 {
            addressArray.removeAll()
            addressIdArray.removeAll()
            latitudeArray.removeAll()
            longitudeArray.removeAll()
            isSearching = false
            tableView.reloadData()

        } else {
            addressArray.removeAll()
            addressIdArray.removeAll()
            latitudeArray.removeAll()
            longitudeArray.removeAll()
            isSearching = false
            tableView.reloadData()
        }
    }
    
    // MARK: - Private Methods
    
    fileprivate func CameFromJobFlowAndCrossButtonTapped() {
        
            
            if let viewControllers = navigationController?.viewControllers {
                for vc in viewControllers {
                    if vc.isKind(of: SuggestedMoversViewController.self) {
                        self.navigationController?.popToViewController(vc, animated: false)
                    }
                }
            }
    }
    
    func getAddressFromPlaceId()  {
        let placesClient = GMSPlacesClient()
        
        for placeId in addressIdArray {
            
            placesClient.lookUpPlaceID(placeId, callback: { (place, error) -> Void in
                print(place)
                
                if let error = error {
                    print("lookup place id query error: \(error.localizedDescription)")
                    return
                }
                
                guard let place = place else {
                    return
                }
                
                if self.addressArray.contains("\(place.name ?? ""), \(place.formattedAddress!)") == false {
                    
                    if (place.formattedAddress?.contains(place.name ?? "")) == false {
                        self.addressArray.append("\(place.name ?? ""), \(place.formattedAddress ?? "")")
                        
                    } else {
                        self.addressArray.append("\(place.formattedAddress ?? "")")
                    }
                    
                    self.tableView.isHidden = false
                }
                
                self.latitudeArray.append(String(place.coordinate.latitude))
                self.longitudeArray.append(String(place.coordinate.longitude))
                print("Place name \(place.name ?? "")")
                print("Place address \(String(describing: place.formattedAddress ?? ""))")
                print("Place placeID \(place.placeID ?? "")")
                print("Place attributions \(String(describing: place.attributions))")
                
                if self.addressTextField.text == "" {
                    self.addressArray = []
                    self.isSearching = false
                }
                
                self.tableView.reloadData()
                
            })
        }
    }
    
    
    
    func sendLocationAddress(address: String, line1: String, line2: String ,lat: Double, long:Double, state:String, city:String,country: String) {
        
        if line1 == "" {
            let addressDetailsViewController = AddressDetailsViewController()

            addressDetailsViewController.address = address
            addressDetailsViewController.line1 = line1
            addressDetailsViewController.line2 = line2
            addressDetailsViewController.isServiceAddress = self.isServiceAddress
            addressDetailsViewController.isHomeAddress = self.isHomeAddress
            addressDetailsViewController.isWorkAddress = self.isWorkAddress
            addressDetailsViewController.isFromJobDetail = self.isFromJobDetail
            addressDetailsViewController.lat = lat
            addressDetailsViewController.long = long
            addressDetailsViewController.city = city
            addressDetailsViewController.state = state
            addressDetailsViewController.country = country
            addressDetailsViewController.delegate = self

            addressDetailsViewController.addCustomBackButton(isLargeNavigation: true)
//            User.shared.country = country
//            User.shared.city = city
//            User.shared.state = state
//            User.shared.address = address
//            User.shared.lastLocation = CLLocationCoordinate2D(latitude: lat, longitude: long)
//            User.shared.streetAddressLine1 = line1
            navigationController?.pushViewController(addressDetailsViewController, animated: true)
        } else  {
            User.shared.country = country
            User.shared.city = city
            User.shared.state = state
            User.shared.address = address
            User.shared.lastLocation = CLLocationCoordinate2D(latitude: lat, longitude: long)
            User.shared.streetAddressLine1 = line1
            //User.shared.streetAddressLine2 = self.thirdTextFeild.text ?? ""
            
            if let navController = self.navigationController {
                navController.popViewController(animated: true)
            }
            
            self.delegate?.updateView()
            ///UserDefaults.standard.set(true, forKey: kGetLocationIfNotSet)
        }
        
        
    }
    
    
    func showLocationAlert() {
        
        let message = "Location permission is disabled. Please enable them from application settings.".localized
        
        let alertController = UIAlertController (title: message, message: "", preferredStyle: .alert)
        
        let settingsAction = UIAlertAction(title: "Settings", style: .default) { (_) -> Void in
            
            guard let settingsUrl = URL(string: UIApplication.openSettingsURLString) else {
                return
            }
            
            if UIApplication.shared.canOpenURL(settingsUrl) {
                
                UIApplication.shared.open(settingsUrl, completionHandler: { (success) in
                    print("Settings opened: \(success)") // Prints true
                })
            }
        }
        
        alertController.addAction(settingsAction)
        present(alertController, animated: true, completion: nil)
    }
}

extension SetLocationViewController: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        
        if isSearching || UserDefaults.standard.bool(forKey: kIsGuestUserLoggedIn) {
            return 1
        }
        
        return 2
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        if isSearching {
            return addressArray.count
        }
        
        if section == 0 {
            return 2
        }
        
        return dataSource.addresses.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        if isSearching {
            let cell = UITableViewCell()
            cell.textLabel?.text = addressArray[indexPath.row]
            return cell
        }
        
        switch indexPath.section {
            
        case 0:
            
            switch indexPath.row {
                
            case 0:
                
                let cell = SetLocationFromTableViewCell.cellForTableView(tableView: tableView)
                cell.iconImageView.image = #imageLiteral(resourceName: "icon_search_current_loc")
                cell.titleLabel.text = currentLocText
                return cell
                
            default:
                let cell = SetLocationFromTableViewCell.cellForTableView(tableView: tableView)
                cell.iconImageView.image = #imageLiteral(resourceName: "icon_set_location")
                cell.titleLabel.text = setLocOnMapText
                return cell
            }
            
        default:
            
            let savedLocation = dataSource.addresses[indexPath.row]
            
            if savedLocation.latitude == 0.0 && savedLocation.longitude == 0.0 && savedLocation.type == 1 {
                let cell = SetLocationFromTableViewCell.cellForTableView(tableView: tableView)
                cell.iconImageView.image = #imageLiteral(resourceName: "icon_home_filled")
                cell.titleLabel.text = "Add Home".localized
                return cell
            }
            
            if savedLocation.latitude == 0.0 && savedLocation.longitude == 0.0 && savedLocation.type == 2 {
                let cell = SetLocationFromTableViewCell.cellForTableView(tableView: tableView)
                cell.iconImageView.image = #imageLiteral(resourceName: "jobs")
                cell.titleLabel.text = "Add Work".localized
                return cell
            }
            
            let cell = AddressTableViewCell.cellForTableView(tableView: tableView)
            cell.addressTitleLabel.text = "Others"
            
            if savedLocation.streetAddressLine1.isEmpty && savedLocation.streetAddressLine2.isEmpty {
                cell.addressDetailLabel.text = savedLocation.primaryAddress

            } else if savedLocation.streetAddressLine1.isEmpty && !savedLocation.streetAddressLine2.isEmpty {
                cell.addressDetailLabel.text = "\(savedLocation.streetAddressLine2)\n\(savedLocation.primaryAddress)"

            } else if !savedLocation.streetAddressLine1.isEmpty && savedLocation.streetAddressLine2.isEmpty {
                cell.addressDetailLabel.text = "\(savedLocation.streetAddressLine1)\n\(savedLocation.primaryAddress)"

            } else if !savedLocation.streetAddressLine1.isEmpty && !savedLocation.streetAddressLine2.isEmpty {
                cell.addressDetailLabel.text = "\(savedLocation.streetAddressLine2)\n\(savedLocation.streetAddressLine1)\n\(savedLocation.primaryAddress)"
            }
            
            if savedLocation.type == 1 {
                
                cell.addressTitleLabel.text = "Home".localized
                cell.iconImageView.image = #imageLiteral(resourceName: "icon_home_filled")
                cell.editHomeWorkButton.isHidden = false
                cell.editHomeWorkButton.tag = 1
                cell.editHomeWorkButton.addTarget(self, action: #selector(self.editButtonTapped(button:)), for: .touchUpInside)

            } else if savedLocation.type == 2 {
                
                cell.addressTitleLabel.text = "Work".localized
                cell.iconImageView.image = #imageLiteral(resourceName: "jobs")
                cell.editHomeWorkButton.isHidden = false
                cell.editHomeWorkButton.tag = 2
                cell.editHomeWorkButton.addTarget(self, action: #selector(self.editButtonTapped(button:)), for: .touchUpInside)

            } else {
                let tt = savedLocation.primaryAddress.components(separatedBy: ",")
                cell.addressTitleLabel.text = tt.first ?? savedLocation.primaryAddress
                cell.iconImageView.image = #imageLiteral(resourceName: "icon_location")
                cell.editHomeWorkButton.isHidden = true
            }
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        if isSearching {
            print("\(addressArray[indexPath.row])")
            addressTextField.text = addressArray[indexPath.row]
            
            let coordinate = CLLocationCoordinate2D(latitude: Double(latitudeArray[indexPath.row])!, longitude: Double(longitudeArray[indexPath.row])!)
            
            Utility.showLoading(viewController: self)
            
            Utility.reverseGeocodeCoordinate(coordinate: coordinate) { (address,state,city,country ,error)  in
                Utility.hideLoading(viewController: self)
                
                if error == nil {
                    
                    self.addressTextField.resignFirstResponder()
                    self.sendLocationAddress(address: self.addressArray[indexPath.row], line1: "", line2: "", lat: Double(self.latitudeArray[indexPath.row])!, long:Double(self.longitudeArray[indexPath.row])!, state: state, city: city, country: country )
                }
            }
            
            return
        }
        
        if indexPath.section == 0 {
            
            if indexPath.row == 0 {
                
                if CLLocationManager.locationServicesEnabled() {
                    
                    switch CLLocationManager.authorizationStatus() {
                        
                        
                    case .authorizedAlways, .authorizedWhenInUse:
                        
                        Utility.getCurrentLocationAddress(viewController: self) { (address, state,city,country,error) in
                            
                            if error == nil {
                                
                                self.addressTextField.text = address
                                User.shared.permanentAddress = address
                                User.shared.lastLocation.latitude = User.shared.locationManager.location?.coordinate.latitude ?? 0.0
                                User.shared.lastLocation.longitude = User.shared.locationManager.location?.coordinate.longitude ?? 0.0
                                //CreateJob.shared().primaryAddress = address
                                self.sendLocationAddress(address: address, line1: User.shared.streetAddressLine1, line2: "", lat: User.shared.lastLocation.latitude, long:User.shared.lastLocation.longitude, state: state, city: city, country: country)
                                
                                if self.getBackToSuggestedBarbers {
                                        
                                    self.CameFromJobFlowAndCrossButtonTapped()
                                    
                                }
                                
                            }
                        }
                    case .notDetermined, .restricted, .denied:
                        showLocationAlert()
                        
                    }
                } else {
                    print("Location services are not enabled")
                }
                
            } else if indexPath.row == 1 {
                let mapViewController = MapViewController()
                mapViewController.delegateHomeVC = self
                mapViewController.isHomeAddress = self.isHomeAddress
                mapViewController.isWorkAddress = self.isWorkAddress
                mapViewController.title = self.title
                //mapViewController.addCustomBackButton(isLargeNavigation: true)
                
                self.navigationController?.pushViewController(mapViewController, animated: true)
            }
            
        } else {
            
                    //self.selectedAddress = self.dataSource.addresses[indexPath.row]
            if indexPath.row == 0 && dataSource.addresses[0].latitude == 0.0 && dataSource.addresses[0].longitude == 0.0 {
                isHomeAddress = true
                isWorkAddress = false
                isServiceAddress = false
                setupViewController()
                addressTextField.becomeFirstResponder()
                return
                
            } else if indexPath.row == 1 && dataSource.addresses[1].latitude == 0.0 && dataSource.addresses[1].longitude == 0.0 {
                isWorkAddress = true
                isHomeAddress = false
                isServiceAddress = false
                setupViewController()
                addressTextField.becomeFirstResponder()
                return
            }
            
            self.sendLocationAddress(address: self.dataSource.addresses[indexPath.row].primaryAddress, line1: self.dataSource.addresses[indexPath.row].streetAddressLine1, line2: self.dataSource.addresses[indexPath.row].streetAddressLine2, lat: self.dataSource.addresses[indexPath.row].latitude, long: self.dataSource.addresses[indexPath.row].longitude, state: dataSource.addresses[indexPath.row].state, city: self.dataSource.addresses[indexPath.row].city, country: dataSource.addresses[indexPath.row].country)
        }
    }
}

extension SetLocationViewController: GMSAutocompleteViewControllerDelegate, GMSAutocompleteFetcherDelegate, MapViewControllerDelegate {
    
    // MARK: - GMSAutocompleteViewControllerDelegate
    
    func viewController(_ viewController: GMSAutocompleteViewController, didAutocompleteWith place: GMSPlace) {
        
        dismiss(animated: true) {
        }
    }
    
    func viewController(_ viewController: GMSAutocompleteViewController, didFailAutocompleteWithError error: Error) {
    }
    
    func wasCancelled(_ viewController: GMSAutocompleteViewController) {
    }
    
    // MARK: - GMSAutocompleteFetcherDelegate
    
    func didAutocomplete(with predictions: [GMSAutocompletePrediction]) {
        let resultsStr = NSMutableString()
        addressArray.removeAll()
        addressIdArray.removeAll()
        latitudeArray.removeAll()
        longitudeArray.removeAll()
        tableView.reloadData()
        
        for prediction in predictions {
            resultsStr.appendFormat("%@\n", prediction.attributedSecondaryText ?? prediction.attributedPrimaryText)
            // print("Address is \(prediction.attributedSecondaryText)")
            addressIdArray.append(prediction.placeID)
        }
        
        getAddressFromPlaceId()
    }
    
    func didFailAutocompleteWithError(_ error: Error) {
        print(error)
    }
    
    // MARK: - MapViewControllerDelegate
    
    func updateLocation(sourceCoordinates: CLLocationCoordinate2D, state: String , city:String,country: String, address: String) {
        self.addressTextField.text = address
        User.shared.permanentAddress = address
        
        sendLocationAddress(address: address, line1: User.shared.streetAddressLine1, line2: "", lat:sourceCoordinates.latitude, long: sourceCoordinates.longitude, state: state, city: city, country: country)
    }
}

extension SetLocationViewController: AddressDetailsViewControllerDelegate {
    
    func didUpdateAddress() {
        self.delegate?.updateView()
        isServiceAddress = true
        isWorkAddress = false
        isHomeAddress = false
        
        if !isSignUp {
            loadData()
        }
        viewWillAppear(false)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            self.navigationController?.popViewController(animated: true)
        }
    }
}

