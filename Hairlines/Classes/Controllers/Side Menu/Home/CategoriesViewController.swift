//
//  CategoriesViewController.swift
//  Runnahs
//
//  Created by Zeeshan@MobInspire on 11/05/2018.
//  Copyright © 2018 MobInspire. All rights reserved.
//

import UIKit
import ObjectMapper
import CoreLocation

class CategoriesViewController: UIViewController {
    
    // MARK: - Variables And Constants
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var locationView : UIView!
    @IBOutlet weak var nameLabel : UILabel!
    @IBOutlet weak var addressLabel: UILabel!
    @IBOutlet weak var locationLabel : UILabel!
    @IBOutlet weak var arrowImageView: UIImageView!
    @IBOutlet weak var messageLabel: UILabel!
    @IBOutlet weak var backgroundView  : UIView!
    
    let titleView = OldCategoryTitleView.instanceFromNib()
    
    var errorCheck = false
    var manager = CLLocationManager()
    var offSet = 0
    var limit = 0
    var dataSource = Mapper<Services>().map(JSON: [:])!
    var unratedJob = Mapper<UnRatedJob>().map(JSONObject: [:])!
    var isShowLazyLoading = false
    var isLoading = false
    var isFirstLoad = true
    var isLocationAllowed = true
    var allLocationAllowed:[RegionSubModel] = []

    
    
    // MARK: - UIViewController Method
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        tableView.delegate = self
        tableView.dataSource = self
        
        ///if UserDefaults.standard.bool(forKey: kGetLocationIfNotSet) == false {
            setUpViewController()
        ///}
            
        
        
        
        APIClient.shared.getTermsConditionUpdate({ (res, err) in
            
            if err != nil {
                
            } else {
                
                if let termsData = Mapper<TermsCondition>().map(JSONObject: res) {
                    User.shared.termsDescription = termsData.termAndConditionDescription
                    User.shared.privacyDescription = termsData.privacyPolicyDescription
                }
            }
        })
        
        loadData()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.isNavigationBarHidden = true
        let appDelegate = UIApplication.shared.delegate as! AppDelegate
        appDelegate.delegate = self
//        CreateJob.destroy()
        
        ///self.checkUnRatedJob()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.navigationController?.isNavigationBarHidden = false
    }
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        checkRegion(lat: User.shared.lastLocation.latitude, long: User.shared.lastLocation.longitude)
        let shortCity = User.shared.city.components(separatedBy: " ")
        if User.shared.address != "" {
            self.locationLabel.text = "\(User.shared.address), \(shortCity.first ?? User.shared.city), \(User.shared.country)"
        } else {
            self.locationLabel.text = "No location fetched"
        }
        
        self.offSet = 0
        
        
        if !UserDefaults.standard.bool(forKey: kIsGuestUserLoggedIn) {
            ///fetchFacilitiesList()
        }
        
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        messageLabel.layoutIfNeeded()
        backgroundView.roundCorners(uiViewCorners: .bottom, radius: 6)
        backgroundView.applyGradient(withColours: [#colorLiteral(red: 0.3137254902, green: 0.3607843137, blue: 0.6078431373, alpha: 1) , UIColor.buttonPrimary()], gradientOrientation: .horizontal)
    }
    
    // MARK: - UIViewController Helper Methods
    
    private func setUpViewController() {
        
        
        
        Utility.getCurrentLocationAddress(viewController: self) { (address, city, state, country, error) in
            
            if error == nil {
                Utility.getCountry(handler: { (country) in
                    print(country)
                })
                
                let comp = address.components(separatedBy: ",")
                
                
                    User.shared.address = comp.count >= 2 ? "\(comp[0]), \(comp[1])" : address
                    User.shared.state = state
                    User.shared.city = city
                    User.shared.country = country
                    
                    
                    User.shared.streetAddressLine1 = ""
                    User.shared.streetAddressLine2 = ""
                    
                    let shortCity = User.shared.city.components(separatedBy: " ")
                if User.shared.address != "" {
                    self.locationLabel.text = "\(User.shared.address), \(shortCity.first ?? User.shared.city), \(User.shared.country)"
                } else {
                    self.locationLabel.text = "No location fetched"
                }
                    
                    
                    
                
                
                
                
                
                self.messageLabel.text = "How can we help you today ?".localized
                self.messageLabel.layoutIfNeeded()
                self.addressLabel.text = "Your Service Location".localized
                self.addTapGestureToLocationView()
                
                self.nameLabel.text = "Welcome ".localized + " \(User.shared.firstName) \(User.shared.lastName)"
                self.checkRegion(lat: User.shared.lastLocation.latitude, long: User.shared.lastLocation.longitude)
                self.checkVersion()
                
            } else {
                self.setUpViewController()
            }
        }
        
    }
    
    func checkRegion(lat:Double, long:Double) {
        APIClient.shared.checkRegion(WithType: lat, long: long) { (result, error) in
            if(error != nil){
                if let  mymessage = result?.message {
                    NSError.showErrorWithMessage(message: mymessage ?? "Sorry not sure your region is allowed or not.", viewController: self)
                }
                
                //self.isLocationAllowed = false
            }else{
                if let data = Mapper<regionModel>().map(JSONObject: result) {
                    self.isLocationAllowed = data.isLocationAllowed
                    self.allLocationAllowed = data.allowedLocations
                    if(self.isLocationAllowed == false){
                        let popUp = RegionPopUpViewController()
                        popUp.allLocations = data.allowedLocations
                        popUp.modalPresentationStyle = .overCurrentContext
                        self.present(popUp, animated: true, completion: nil)
                    }
                    print(data.allowedLocations)
                }
            }
        }
    }
    
    
    func addTapGestureToLocationView() {
        let tap = UITapGestureRecognizer(target: self, action: #selector(locationViewTapped(_:)))
        tap.numberOfTapsRequired = 1
        locationView.addGestureRecognizer(tap)
    }
    
    
    
    // MARK: - Selectors
    
    @objc func locationViewTapped(_ sender : UITapGestureRecognizer) {
        
        let controller = SetLocationViewController()
        controller.isServiceAddress = true
        controller.addCustomBackButton(isLargeNavigation: true)
        
        self.navigationController?.pushViewController(controller, animated: true)

        //let setLocationViewController = SetLocationViewController()
        //setLocationViewController.isServiceAddress = true
        
        //let navigationController = UINavigationController(rootViewController: setLocationViewController)
        //navigationController.isNavigationBarHidden = true
        
        //self.present(navigationController, animated: true, completion: nil)
    }
    
    // MARK: -  IBActions
    
    @IBAction func settingsButtonTapped(_ sender : UIButton) {
        slideMenuController()?.toggleLeft()
    }
    
    // MARK: - Private Methods
    
    func checkVersion() {
        
        APIClient.shared.checkVersion { (result, error) in
            
            if error != nil {
                print("There is some error")
            } else {
                
                if let data = Mapper<AppVersion>().map(JSONObject: result) {
                    data.isUpdateRequired = false
                    
                    if data.isUpdateRequired {
                        let alert = UIAlertController(title: "",
                                                      message: "Hey! Great News. We have Successfully Upgraded. In order to continue enjoying our services, you are requested to Download the most recent Updates.".localized,
                                                      preferredStyle: UIAlertController.Style.alert)
                        alert.addAction(UIAlertAction(title: "Download Updates".localized,
                                                      style: UIAlertAction.Style.default,
                                                      handler: {(alert: UIAlertAction!) in
                                                        let appStoreLink = User.shared.iosUserAppUrl
                                                        if let url = URL(string: appStoreLink), UIApplication.shared.canOpenURL(url) {
                                                            // Attempt to open the URL.
                                                            UIApplication.shared.open(url, options: [:], completionHandler: {(success: Bool) in
                                                                if success {
                                                                    print("Launching \(url) was successful")
                                                                }})
                                                        }
                        }))


                        if !data.forcefullyUpdateRequired {

                            alert.addAction(UIAlertAction(title: "Cancel".localized, style: .cancel, handler: {(alert: UIAlertAction!) in
                            }))
                        }

                        self.present(alert, animated: true, completion: nil)

                    } else {
                        self.checkUnRatedJob()
                    }
                }
            }
        }
    }
    
    func checkTermsCondition() {
        Utility.showLoading(viewController: self)
        
        APIClient.shared.checkTermsConditionUpdate { (result, error) in
            Utility.hideLoading(viewController: self)
            
            if error != nil {
                
                ////self.checkUnRatedJob()
                
            } else {
                
                if let data = Mapper<TermsCondition>().map(JSONObject: result) {
                    
                    if !data.isPrivacyPolicyUpdated && !data.isTermAndConditionUpdated {
                        self.checkUnRatedJob()
                        
                    } else {
                        APIClient.shared.getTermsConditionUpdate({ (res, err) in
                            
                            if err != nil {
                                 Utility.hideLoading(viewController: self)
                                err?.showErrorBelowNavigation(viewController: self)
                                
                            } else {
                                if let termsData = Mapper<TermsCondition>().map(JSONObject: res) {
                                    User.shared.termsDescription = termsData.termAndConditionDescription
                                    User.shared.privacyDescription = termsData.privacyPolicyDescription
                                    termsData.isPrivacyPolicyUpdated = data.isPrivacyPolicyUpdated
                                    termsData.isTermAndConditionUpdated = data.isTermAndConditionUpdated
                                    
                                    if !(termsData.termAndConditionId.isEmpty) || !(termsData.privacyPolicyId.isEmpty) {
                                        let termsVC = TermsConditionViewController()
                                        termsVC.dataSource = termsData
                                        
                                        let navigationController = UINavigationController()///CustomLargeNavigationController()
                                        navigationController.viewControllers = [termsVC]
                                        
                                        self.present(navigationController, animated: true, completion: nil)
                                    }
                                }
                            }
                        })
                    }
                }
            }
        }
    }
    
    func checkUnRatedJob() {
        
        unratedJob.fetchUnRatedJob(viewController: self) { (result, error) in
            
            if error == nil {
                self.unratedJob = result
                
                if result.isUnratedJobExist {
                    let jobCompletedPopupViewController = JobCompletedPopupViewController()
                    jobCompletedPopupViewController.modalPresentationStyle = .overCurrentContext
                    jobCompletedPopupViewController.dataSource.jobId = result.jobId
                    jobCompletedPopupViewController.dataSource.name = result.name
                    jobCompletedPopupViewController.dataSource.avgRating = result.avgRating
                    jobCompletedPopupViewController.dataSource.profileImage = result.profileImage
                    jobCompletedPopupViewController.dataSource.spProfileId = result.spProfileId
                    jobCompletedPopupViewController.dataSource.gratuities = result.gratuities
                    self.present(jobCompletedPopupViewController, animated: true, completion: nil)
                }
            } else {
                print("There is some error")
            }
        }
    }
    
    func loadData() {
        
        if isLoading {
            return
        }
        isLoading = true

        if offSet == 0 {
            Utility.showLoading(viewController: self)

        } else {
            self.isShowLazyLoading = true
            self.tableView.reloadData()
            self.tableView.scrollToRow(at: IndexPath(row: self.dataSource.services.count - 1, section: 0), at: .top, animated: true)
        }

        APIClient.shared.getAllServices() { (result, error) in
            self.isLoading = false

            if self.offSet == 0 {
                Utility.hideLoading(viewController: self)

            } else {
                self.isShowLazyLoading = true
            }

            if error != nil {
                error?.showErrorBelowNavigation(viewController: self)

            } else {

                if let data = Mapper<Services>().map(JSONObject: result) {

                        if self.offSet == 0 {
                            self.dataSource.services = data.services

                        } else {
                            self.dataSource.services.append(contentsOf: data.services)
                        }

                        self.offSet += data.services.count
                        self.limit = data.services.count

                        self.tableView.reloadData()
                }
            }
        }
    }
    
//    func loadData() {
//        
//        if isLoading {
//            return
//        }
//        isLoading = true
//
//        if offSet == 0 {
//            Utility.showLoading(viewController: self)
//
//        } else {
//            self.isShowLazyLoading = true
//            self.tableView.reloadData()
//            self.tableView.scrollToRow(at: IndexPath(row: self.dataSource.serviceTypes.count - 1, section: 0), at: .top, animated: true)
//        }
//        APIClient.shared.getServiceTypes { (result, error) in
//            self.isLoading = false
//
//            if self.offSet == 0 {
//                Utility.hideLoading(viewController: self)
//
//            } else {
//                self.isShowLazyLoading = false
//            }
//
//            if error != nil {
//                error?.showErrorBelowNavigation(viewController: self)
//
//            } else {
//
//                if let data = Mapper<Services>().map(JSONObject: result) {
//
//                        if self.offSet == 0 {
//                            self.dataSource.serviceTypes = data.serviceTypes
//
//                        } else {
//                            self.dataSource.serviceTypes.append(contentsOf: data.serviceTypes)
//                        }
//
//                    self.offSet += data.serviceTypes.count
//                    self.limit = data.serviceTypes.count
//
//                    self.tableView.reloadData()
//                }
//            }
//        }
//    }
    
    func fetchFacilitiesList() {
        
        APIClient.shared.fetchFacilities { (result, error) in
            
            if let dictionary = result as? [String: [String]] {
                let facilities = dictionary["facilities"] ?? []
                
                if facilities.count == 0 {
                    self.showFacilitiesViewController()
                }
            }
        }
        
    }
    
    func showFacilitiesViewController() {
        let facilitiesViewController = FacilitiesViewController()
        facilitiesViewController.modalPresentationStyle = .overCurrentContext
        
        self.present(facilitiesViewController, animated: true, completion: nil)
    }
    
}

extension CategoriesViewController: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        if dataSource.services.count > 0 || isFirstLoad {
            tableView.backgroundView = UIView()
            isFirstLoad = false
            return dataSource.services.count
        }

        
        //Utility.emptycollectionViewMessageWithImage(message: "No service found".localized, collectionView: )
            return 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = ServiceTypeTableViewCell.cellForTableView(tableView: tableView, atIndexPath: indexPath)
        let service = dataSource.services[indexPath.row]
        
        cell.serviceTitleLabel.text = service.serviceName
        cell.serviceDetailLabel.text = service.serviceDescription
        
        cell.selectionStyle = .none
        //cell.selectServiceButton.tag = indexPath.row
        //cell.selectServiceButton.addTarget(self, action: #selector(selectServiceButtonTapped(_:)), for: .touchUpInside)
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        if indexPath.row == 0 {
            if dataSource.services[indexPath.row].subServices.isEmpty {
                
                NSError.showErrorWithMessage(message: "There are no Sub Services.", viewController: self, type: .error)
                
//                let subServiceVC = CleanerRequiredViewController()
//                subServiceVC.addCustomBackButton(isLargeNavigation: true)
//                self.navigationController?.pushViewController(subServiceVC, animated: true)

                
            } else {
                let subServiceVC = SubServicesViewController()
                subServiceVC.addCustomBackButton(isLargeNavigation: true)
                subServiceVC.serviceId = dataSource.services[indexPath.row].id
                
                //CreateJob.shared().subServiceTypeId = dataSource.serviceTypes[indexPath.row].id
                
                CreateJob.shared().serviceId = dataSource.services[indexPath.row].id
                CreateJob.shared().servicesName = dataSource.services[indexPath.row].serviceName
                CreateJob.shared().servicesDescription = dataSource.services[indexPath.row].serviceDescription
                CreateJob.shared().serviceImage = dataSource.services[indexPath.row].serviceImage
                
                
                
                self.navigationController?.pushViewController(subServiceVC, animated: true)
            }
        }else {
            let subServiceVC = CleanerRequiredViewController()
            subServiceVC.addCustomBackButton(isLargeNavigation: true)
            self.navigationController?.pushViewController(subServiceVC, animated: true)
        }
        
        
        
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 150
    }
    
    // MARK: - UIScrollView Delegate
    
        func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
    
            if ((tableView.contentOffset.y + tableView.frame.size.height) >= tableView.contentSize.height) {
    
                if limit >= 10 {
//                    loadData()
                }
            }
        }

}



//extension CategoriesViewController: UITableViewDelegate, UITableViewDataSource {
//    
//    func numberOfSections(in tableView: UITableView) -> Int {
//        return 1
//    }
//    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
//        
//        if dataSource.serviceTypes.count > 0 || isFirstLoad {
//            tableView.backgroundView = UIView()
//            isFirstLoad = false
//            return dataSource.serviceTypes.count
//        }
//
//        
//        //Utility.emptycollectionViewMessageWithImage(message: "No service found".localized, collectionView: )
//        
//        Utility.emptyTableViewMessageWithImage(image: #imageLiteral(resourceName: "no_notification"), message: "No service found", viewController: self, tableView: tableView)
//            return 0
//    }
//    
//    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
//        
//        let cell = ServiceTypeTableViewCell.cellForTableView(tableView: tableView, atIndexPath: indexPath)
//        let service = dataSource.serviceTypes[indexPath.row]
//        cell.serviceTitleLabel.text = service.serviceTypeName
//        ///cell.serviceDetailLabel.text = service.serviceTypeDescription
//        cell.serviceDetailLabel.isHidden = true
//        cell.selectionStyle = .none
//        
//        return cell
//        
//        
//    }
//    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
//        //cell.applyGradient(withColours: [#colorLiteral(red: 0.3137254902, green: 0.3607843137, blue: 0.6078431373, alpha: 1) , UIColor.buttonPrimary()], gradientOrientation: .horizontal, radius: 6.0)
//        
//    }
//    
//    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
//        guard isLocationAllowed else {
//            let popUp = RegionPopUpViewController()
//            popUp.allLocations = self.allLocationAllowed
//            popUp.modalPresentationStyle = .overCurrentContext
//            self.present(popUp, animated: true, completion: nil)
//            return
//        }
//        CreateJob.shared().city = User.shared.city
//        CreateJob.shared().state = User.shared.state
//        CreateJob.shared().country = User.shared.country
//        CreateJob.shared().primaryAddress = User.shared.address
//        CreateJob.shared().latitude = User.shared.lastLocation.latitude
//        CreateJob.shared().longitude = User.shared.lastLocation.longitude
//        CreateJob.shared().streetAddressLine1 = User.shared.streetAddressLine1
//        CreateJob.shared().streetAddressLine2 = User.shared.streetAddressLine2
//        
//        //CreateJob.shared().serviceId = dataSource.services[indexPath.row].id
//        //CreateJob.shared().serviceName = dataSource.services[indexPath.row].serviceName
//        //CreateJob.shared().servicesDescription = dataSource.serviceTypes[indexPath.row].serviceDescription
//        //CreateJob.shared().serviceImage = dataSource.services[indexPath.row].serviceImage
//        
//        CreateJob.shared().serviceTypeId = dataSource.serviceTypes[indexPath.row].id
//        CreateJob.shared().serviceTypeName = dataSource.serviceTypes[indexPath.row].serviceTypeName
//        CreateJob.shared().serviceTypeDescription = dataSource.serviceTypes[indexPath.row].serviceTypeDescription
//        CreateJob.shared().serviceTypeImage = dataSource.serviceTypes[indexPath.row].serviceTypeImage
//        
//        
//        
//        
//        if indexPath.row == 0 {
//            CreateJob.shared().isJobOfferedFor = 0
//            CreateJob.shared().serviceName = dataSource.serviceTypes[indexPath.row].serviceTypeName
//            let subServiceVC = ServicesViewController()
//            subServiceVC.addCustomBackButton(isLargeNavigation: true)
//            //subServiceVC.serviceId = dataSource.serviceTypes[indexPath.row].id
//            self.navigationController?.pushViewController(subServiceVC, animated: true)
//            
//        } else {
//            CreateJob.shared().isJobOfferedFor = 1
//            CreateJob.shared().serviceName = dataSource.serviceTypes[indexPath.row].serviceTypeName
//            let userJobDetailViewController = UserJobDetailViewController()
//            userJobDetailViewController.addCustomBackButton(isLargeNavigation: true)
//            //subServiceVC.serviceId = dataSource.serviceTypes[indexPath.row].id
//            self.navigationController?.pushViewController(userJobDetailViewController, animated: true)
//            
//        }
//        
//        
//        
//    }
//    
//    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
//        return 150
//    }
//    
//    // MARK: - UIScrollView Delegate
//    
//        func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
//    
//            if ((tableView.contentOffset.y + tableView.frame.size.height) >= tableView.contentSize.height) {
//    
//                if limit >= 10 {
//                    loadData()
//                }
//            }
//        }
//
//}



extension CategoriesViewController: ApplicationMainDelegate {
    
    func didRecievejobTimeOutEvent(data: UserPushNotitfication) {
        
        if CreateJob.shared().subServiceId != "" {
            let suggestedMoversViewController = SuggestedMoversViewController()
            suggestedMoversViewController.addCustomBackButton(isLargeNavigation: true)
            self.navigationController?.pushViewController(suggestedMoversViewController, animated: true)
        }
    }
    
    
    func didRecieveNotificationFromAdminEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveAdminCompleteJobEvent(data: UserPushNotitfication) {
        
    }
    
    
    func didRecieveSpOfferAcceptedEvent(data: UserPushNotitfication) {
        
    }
    
    
    func didReceiveNewMessageEvent(message: Message) {
        
    }
    
    func didRecieveSpOfferRejectedEvent(data: UserPushNotitfication) {
        
        if CreateJob.shared().subServiceId != "" {
            
            let suggestedMoversViewController = SuggestedMoversViewController()
            suggestedMoversViewController.jobId = data.jobId
            suggestedMoversViewController.addCustomBackButton(isLargeNavigation: true)
            self.navigationController?.pushViewController(suggestedMoversViewController, animated: true)
        }
    }
    
    
    
    func didRecieveSpOnWayEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpArrivedEvent(data: UserPushNotitfication) {
    }
    
    func didRecieveSpStartJobEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpCompleteJobEvent(data: UserPushNotitfication) {
        didBecomeActive()
    }
    
    func didRecieveSpCancelJobEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpResumeJobEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpPauseJobEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpLocationTrackingEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpAddLineItemEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpDeleteLineItemEvent(data: UserPushNotitfication) {
        
    }
    func didRecieveSpUpdateLineItemEvent(data: UserPushNotitfication) {
        
    }
    func didRecieveSpConsultServiceEvent(data: UserPushNotitfication) {
        
    }
    
    func didBecomeActive() {
        //self.checkVersion()
    }
    
}
