//
//  MapViewController.swift
//  EatenHunt
//
//  Created by yasir on 08/03/2018.
//  Copyright © 2018 Umair Afzal. All rights reserved.
//

import UIKit
import GoogleMaps
import GooglePlaces

protocol MapViewControllerDelegate {
    func updateLocation(sourceCoordinates: CLLocationCoordinate2D, state:String, city:String,country:String, address: String)
}

class MapViewController: UIViewController, Boon4TextFieldDelegate, GMSMapViewDelegate, CLLocationManagerDelegate, GMSAutocompleteViewControllerDelegate {

    @IBOutlet weak var tableViewBottomConstraint: NSLayoutConstraint!
    @IBOutlet weak var sourceClearButton: UIButton!
    @IBOutlet weak var mapView: GMSMapView!
    @IBOutlet weak var locationTextField: Boon4TextField!
    @IBOutlet weak var suggestionsTableView: UITableView!
    @IBOutlet weak var confirmButton: TradesMenButton!
    @IBOutlet weak var stackView: UIStackView!
    
    let kLocation = "CurrentLocation"

    var locationManager = CLLocationManager()
    var delegateHomeVC: MapViewControllerDelegate?
    var fetcher: GMSAutocompleteFetcher?
    let userLocationMarker = GMSMarker()
    var addressArray = [String]()
    var addressIdArray = [String]()
    var latitudeArray = [String]()
    var longitudeArray = [String]()
    var isHomeAddress = false
    var isWorkAddress = false
    var sourceCoordinates = CLLocationCoordinate2D()
    var isFirstCall = true

    override func viewDidLoad() {
        super.viewDidLoad()
        do {
            // Set the map style by passing the URL of the local file.
            if let styleURL = Bundle.main.url(forResource: "mapStyle", withExtension: "json") {
                mapView.mapStyle = try GMSMapStyle(contentsOfFileURL: styleURL)
            } else {
                NSLog("Unable to find style.json")
            }
        } catch {
            NSLog("One or more of the map styles failed to load. \(error)")
        }
        mapView.isMyLocationEnabled = true
        mapView.delegate = self
        self.locationManager.requestWhenInUseAuthorization()
        self.locationManager.delegate = self
        self.locationManager.startUpdatingLocation()
        setupViewControlllerUI()
        Utility.hideLoading(viewController: self)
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
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.navigationController?.navigationBar.barTintColor = .white
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
    }

    // MARK: - UIViewController Methods

    func setupViewControlllerUI() {
        
        if Utility.isiphone6Plus() {
            tableViewBottomConstraint.constant = 310
        }
        
        suggestionsTableView.delegate = self
        suggestionsTableView.dataSource = self
        suggestionsTableView.estimatedRowHeight = 44.0
        suggestionsTableView.rowHeight = UITableView.automaticDimension
        suggestionsTableView.backgroundColor = #colorLiteral(red: 1, green: 1, blue: 1, alpha: 1)
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.startUpdatingLocation()
        mapView.delegate = self
        mapView.settings.myLocationButton = true
        mapView.padding = UIEdgeInsets(top: 0, left: 0, bottom: 80, right: 0)

        // Set up the autocomplete filter.
        let filter = GMSAutocompleteFilter()
        let neBoundsCorner = CLLocationCoordinate2D(latitude: -33.843366, longitude: 151.134002)
        let swBoundsCorner = CLLocationCoordinate2D(latitude: -33.875725, longitude: 151.200349)
        _ = GMSCoordinateBounds(coordinate: neBoundsCorner, coordinate: swBoundsCorner)
        //filter.type = .region
        filter.country = User.shared.countryCode
        //filter.country = "MY"

        // Create the fetcher.
        fetcher = GMSAutocompleteFetcher(bounds: nil, filter: filter)
        fetcher?.delegate = self

        locationTextField?.autoresizingMask = .flexibleWidth
        locationTextField?.addTarget(self, action: #selector(textFieldDidChange(textField:)), for: .editingChanged)
        locationTextField.textFieldDelegate = self
        
        stackView.addBackground(color: #colorLiteral(red: 0.9254901961, green: 0.9254901961, blue: 0.9254901961, alpha: 1))
    }

    @IBAction func useThisAddressButtonTapped(_ sender: Any) {

        if locationTextField.text != "" {
            Utility.showLoading(viewController: self)
            
            Utility.reverseGeocodeCoordinate(coordinate: sourceCoordinates) { (address, state, city,country, error) in
                Utility.hideLoading(viewController: self)
                self.navigationController?.popViewController(animated: false)
                self.delegateHomeVC?.updateLocation(sourceCoordinates: self.sourceCoordinates, state:state, city: city,country:country, address: self.locationTextField.text!)
            }

        } else {
            NSError.showErrorWithMessage(message: "Please choose a location to proceed.", viewController: self)
        }
    }

    // MARK: - CLLocationManagerDelegate

    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {

        if status == .authorizedWhenInUse {
            locationManager.startUpdatingLocation()
            mapView.isMyLocationEnabled = true
            mapView.settings.myLocationButton = true

            if let _ = manager.location {
                let position = GMSCameraPosition(target: (locationManager.location?.coordinate)!, zoom: 18, bearing: 0, viewingAngle: 0)
                mapView.animate(to: position)
                reverseGeocodeCoordinate(coordinate: (locationManager.location?.coordinate)!)
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        
        if let _ = manager.location {
            
            if isFirstCall {
                isFirstCall = false
                let position = GMSCameraPosition(target: (locationManager.location?.coordinate)!, zoom: 18, bearing: 0, viewingAngle: 0)
                mapView.animate(to: position)
                reverseGeocodeCoordinate(coordinate: (locationManager.location?.coordinate)!)
            }
        }
    }

    // MARK: - GMSMapViewDelegate
    
    func mapView(_ mapView: GMSMapView, didChange position: GMSCameraPosition) {
        confirmButton.backgroundColor = #colorLiteral(red: 0.6235294118, green: 0.6196078431, blue: 0.6235294118, alpha: 1)
        confirmButton.isUserInteractionEnabled = false
    }

    func mapView(_ mapView: GMSMapView, idleAt position: GMSCameraPosition) {
        var centerPoint = self.mapView.center
        centerPoint.y -= 60 // bcz our pointer is not in exact center of screen
        let centerCoordinate = self.mapView.projection.coordinate(for: centerPoint)
        reverseGeocodeCoordinate(coordinate: centerCoordinate)
    }

    func mapView(_ mapView: GMSMapView, didBeginDragging marker: GMSMarker) {

    }

    func mapView(_ mapView: GMSMapView, didEndDragging marker: GMSMarker) {
    }

    // MARK: - GMSAutocompleteViewControllerDelegate

    func viewController(_ viewController: GMSAutocompleteViewController, didAutocompleteWith place: GMSPlace) {
        mapView.animate(toLocation: place.coordinate)

        dismiss(animated: true) {
            let centerPoint = CGPoint(x: (place.coordinate.latitude), y: (place.coordinate.latitude))
            self.mapView.center = centerPoint
        }
    }

    func viewController(_ viewController: GMSAutocompleteViewController, didFailAutocompleteWithError error: Error) {
    }

    // User canceled the operation.
    func wasCancelled(_ viewController: GMSAutocompleteViewController) {
        dismiss(animated: true, completion: nil)
    }

    // Turn the network activity indicator on and off again.
    func didRequestAutocompletePredictions(_ viewController: GMSAutocompleteViewController) {
        UIApplication.shared.isNetworkActivityIndicatorVisible = true
    }

    func didUpdateAutocompletePredictions(_ viewController: GMSAutocompleteViewController) {
        UIApplication.shared.isNetworkActivityIndicatorVisible = false
    }

    // MARK: - TextFiled Delegate Methods

    @objc func textFieldDidChange(textField: UITextField) {

        if (textField.text?.count)! > 0 {
            fetcher?.sourceTextHasChanged(textField.text!)

        } else if textField.text?.count == 0 {
            addressArray.removeAll()
            addressIdArray.removeAll()
            latitudeArray.removeAll()
            longitudeArray.removeAll()
            suggestionsTableView.isHidden = true

        } else {
            addressArray.removeAll()
            addressIdArray.removeAll()
            latitudeArray.removeAll()
            longitudeArray.removeAll()
            suggestionsTableView.isHidden = false
            suggestionsTableView.reloadData()
        }
    }

    // MARK: - IBActions

    @IBAction func sourceClearButtonTapped(_ sender: Any) {
        locationTextField.text = ""
        sourceClearButton.isHidden = true
    }
    
    @IBAction func crossButtonTapped(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func crossTxtFieldButtonTapped(_ sender: Any) {
        locationTextField.text = ""
        addressArray.removeAll()
        addressIdArray.removeAll()
        latitudeArray.removeAll()
        longitudeArray.removeAll()
        suggestionsTableView.isHidden = true
    }
    
    // MARK: - Private Methods

    func imageWithImage(image:UIImage, scaledToSize newSize:CGSize) -> UIImage{
        UIGraphicsBeginImageContextWithOptions(newSize, false, 0.0);
        image.draw(in: CGRect(origin: CGPoint(x: 0,y :0), size: CGSize(width: newSize.width, height: newSize.height)))
        let newImage:UIImage = UIGraphicsGetImageFromCurrentImageContext()!
        UIGraphicsEndImageContext()
        return newImage
    }

    func reverseGeocodeCoordinate(coordinate: CLLocationCoordinate2D) {
        let geocoder = GMSGeocoder()

        geocoder.reverseGeocodeCoordinate(coordinate) { response, error in
            
            if let address = response?.firstResult() {
                let lines = address.lines!
                self.sourceCoordinates = coordinate
                self.locationTextField.text = lines.joined(separator: " ")
                self.sourceClearButton.isHidden = false
                
                self.confirmButton.backgroundColor = UIColor.buttonPrimary()
                self.confirmButton.isUserInteractionEnabled = true
                
                UIView.animate(withDuration: 0.25) {
                    self.view.layoutIfNeeded()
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

                if self.addressArray.contains("\(place.name), \(place.formattedAddress!)") == false {

                    if (place.formattedAddress?.contains(place.name!)) == false {
                        self.addressArray.append("\(place.name), \(place.formattedAddress!)")

                    } else {
                        self.addressArray.append("\(place.formattedAddress!)")

                    }
                    self.suggestionsTableView.isHidden = false
                }

                self.latitudeArray.append(String(place.coordinate.latitude))
                self.longitudeArray.append(String(place.coordinate.longitude))
                print("Place name \(place.name)")
                print("Place address \(String(describing: place.formattedAddress))")
                print("Place placeID \(place.placeID)")
                print("Place attributions \(String(describing: place.attributions))")

                if self.locationTextField.text == "" {
                    self.addressArray = []
                    self.longitudeArray = []
                    self.latitudeArray = []
                    self.suggestionsTableView.isHidden = true
                }

                self.suggestionsTableView.reloadData()

            })
        }
    }
    

    // MARK: - Selectors

    @objc func deleteButtonTapped(button : UIButton) {
        locationTextField.text = ""
    }
}

extension MapViewController : UITableViewDelegate , UITableViewDataSource, UITextFieldDelegate, GMSAutocompleteFetcherDelegate {

    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return addressArray.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell()
        cell.textLabel?.text = addressArray[indexPath.row]
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {

        if indexPath.row == addressArray.count {
            suggestionsTableView.isHidden = true
            locationTextField.resignFirstResponder()
            return
        }

        sourceCoordinates = CLLocationCoordinate2D(latitude: Double(latitudeArray[indexPath.row])!, longitude: Double(longitudeArray[indexPath.row])!)
        locationTextField.text = addressArray[indexPath.row]
        print("\(addressArray[indexPath.row])")
        suggestionsTableView.isHidden = true

        let location = CLLocationCoordinate2D(latitude: Double(latitudeArray[indexPath.row])!, longitude: Double(longitudeArray[indexPath.row])!)
        mapView.animate(toLocation: location)
        locationTextField.resignFirstResponder()
    }

    func didAutocomplete(with predictions: [GMSAutocompletePrediction]) {
        let resultsStr = NSMutableString()
        addressIdArray.removeAll()
        addressArray.removeAll()
        latitudeArray.removeAll()
        longitudeArray.removeAll()
        suggestionsTableView.reloadData()

        for prediction in predictions {
            resultsStr.appendFormat("%@\n", prediction.attributedSecondaryText ?? prediction.attributedPrimaryText)
            // print("Address is \(prediction.attributedSecondaryText)")
            addressIdArray.append(prediction.placeID)
        }
        getAddressFromPlaceId()
    }

    func didFailAutocompleteWithError(_ error: Error) {
    }

    // MARK: - UItextField Delegate

    func textFieldDidBeginEditing(_ textField: UITextField) {
        sourceClearButton.isHidden = false
    }

    func textFieldDidEndEditing(_ textField: UITextField) {
        suggestionsTableView.isHidden = true
    }
}
