//
//  SuggestedMoversListViewController.swift
//  MovebigUser
//
//  Created by Zeshan on 17/03/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit
import ObjectMapper
import AWSS3


class SuggestedMoversListViewController: UIViewController {
    
    // MARK: - IBOutlets, Variables & Constants
    
    @IBOutlet weak var continueButton: GetTightButton!
    @IBOutlet weak var tableView: UITableView!
    var dataSource = Mapper<SPList>().map(JSON: [:])!
    var moverType: SuggestedMoverType = .freelancer
    var isFirstCall = false
    var offset = 0
    var isLoading = false
    var merchantId = ""
    var isFromSendInvite = false
    var numberOfMoversRequired = 0
    var isFromUserJobDetailVC = false
    
    var dataSources = Mapper<JobDetail>().map(JSONObject: [:])!
    var notSure = true
    var jobId = ""
    var isFromFilterScreenApplied = false
    
    // MARK: - UIViewController Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupViewController()
        setupNavigationBarUI()
        if !isFromFilterScreenApplied
        {
            resetFilters()
        }
        else
        {
            isFromFilterScreenApplied = false
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        switch moverType {
            
        case .companyMover:
            ///self.setupLargeNavigationbar(title: CreateJob.shared().serviceName, detail: "", icon: nil)
            setUPNavigationbar(title: CreateJob.shared().serviceName.localized, detail: "", viewController: self)
            continueButton.isHidden = false
            continueButton.setup()
            
        case .company:
            ///setupLargeNavigationbar(title: "Suggested Barbers", detail: "", icon: nil)
            setUPNavigationbar(title: "Suggested Pro".localized, detail: "", viewController: self)
            continueButton.isHidden = true
            
        case .freelancer:
            ///setupLargeNavigationbar(title: "Suggested Barbers", detail: "", icon: nil)
            setUPNavigationbar(title: "Suggested Pro".localized, detail: "", viewController: self)
            continueButton.isHidden = false
            continueButton.setup()
        }
        offset = 0
        
        if !isFromUserJobDetailVC {
            loadDatas()
//            loadDatas()
//            DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + 2) {
//                self.loadData()
//            }
        } else {
            loadData()
        }
        
        
        
        //// Observer for playing Adhan in foreground & background
        //NotificationCenter.default.addObserver(self, selector: #selector(foregroundAndBackgroundMode(_:)), name: Notification.Name("playAudio"), object: nil)
    }
    
    
    //MARK: - UIViewController Helper Methods
    
    func setupViewController() {
        tableView.tableFooterView = UIView()
        tableView.separatorStyle = .none
    }
    
    func setupNavigationBarUI() {
        
    }
    func resetFilters() {
        CreateJob.shared().barberGender = -1
        CreateJob.shared().isFilterApplied = false
        CreateJob.shared().minRating = 0.0
        CreateJob.shared().maxRating = 5.0
        CreateJob.shared().distance = 0
    }
    // MARK: - Selectors
    
    @objc func checkBoxButtonTapped (_ sender: UIButton) {
        _ = self.dataSource.spList.map({$0.isSelected = false})
        guard let cell = tableView.cellForRow(at: IndexPath(row: sender.tag, section: 0)) as? WorkerTableViewCell else { return }
        cell.checkBoxButton.isSelected = true
        self.dataSource.spList[sender.tag].isSelected = cell.checkBoxButton.isSelected
        CreateJob.shared().worker = self.dataSource.spList[sender.tag]
        CreateJob.shared().selectedSp = self.dataSource.spList[sender.tag]
        
        
        
        if CreateJob.shared().merchantId != self.dataSource.spList[sender.tag].id {
            CreateJob.shared().stylePreferenceImage = ""
        }
        CreateJob.shared().merchantId = self.dataSource.spList[sender.tag].userId
        
        self.tableView.reloadData()
    }
    
    
    @objc private func foregroundAndBackgroundMode(_ notification: Notification) -> Void {
        if let dict = notification.userInfo as NSDictionary? {
            if let name = dict["filterApplied"] as? String {
                
                self.loadData()
            }
        }
            
    }
    
    // MARK: - IBActions
    
    @IBAction func continueButtonTapped(_ sender: UIButton) {
        
        guard isValid() else {
            return
        }
        
        let jobSummaryViewController = JobSummaryViewController()
        jobSummaryViewController.addCustomBackButton(isLargeNavigation: true)
        self.navigationController?.pushViewController(jobSummaryViewController, animated: true)
    }
    
    // MARK: - Private Methods
    

    func loadDatas() {
        
        dataSources.getJobDetails(viewController: self, jobId: jobId) { (result, error) in
            if error == nil {
                self.dataSources = result
                
                //CategoriesViewController data
                CreateJob.shared().city = result.city
                CreateJob.shared().state = result.state
                CreateJob.shared().country = result.country
                CreateJob.shared().primaryAddress = result.primaryAddress
                CreateJob.shared().latitude = result.destinationLat
                CreateJob.shared().longitude = result.destinationLong
                CreateJob.shared().streetAddressLine1 = result.streetAddressLine1
                CreateJob.shared().streetAddressLine2 = result.streetAddressLine2
                
                
                CreateJob.shared().serviceTypeId = result.subServiceId
                CreateJob.shared().serviceTypeName = result.serviceName
                CreateJob.shared().serviceTypeDescription = result.serviceDescription
                CreateJob.shared().serviceTypeImage = result.serviceImage
                
                CreateJob.shared().worker.id = result.spProfileId
                
                
                
                
                CreateJob.shared().worker.profileImage = result.profileImage
                CreateJob.shared().worker.name = result.name
                CreateJob.shared().worker.avgRating = Double(result.avgRating)
                CreateJob.shared().stylePreferenceImage = result.stylePreferenceImage//result.referenceImages[0]
                
                
                //CreateJob.shared().serviceTypeId = dataSource.serviceTypes[indexPath.row].id
                //CreateJob.shared().serviceTypeName = dataSource.serviceTypes[indexPath.row].serviceTypeName
                //CreateJob.shared().serviceTypeDescription = dataSource.serviceTypes[indexPath.row].serviceTypeDescription
                //CreateJob.shared().serviceTypeImage = dataSource.serviceTypes[indexPath.row].serviceTypeImage
                
                
                CreateJob.shared().atUserLocation = true
                CreateJob.shared().atSpLocation = false
                
                if result.isJobOfferedFor == 0 {
                    //CategoriesViewController data
                    CreateJob.shared().isJobOfferedFor = 0
                    CreateJob.shared().serviceName = result.serviceName
                    
                    //ServicesViewController data
                    CreateJob.shared().serviceId = result.serviceId
                    CreateJob.shared().servicesName = result.serviceName
                    CreateJob.shared().servicesDescription = result.serviceDescription
                    CreateJob.shared().serviceImage = result.serviceImage
                    
                    //CreateJob.shared().serviceId = dataSource.services[indexPath.row].id
                    //CreateJob.shared().servicesName = dataSource.services[indexPath.row].serviceName
                    //CreateJob.shared().servicesDescription = dataSource.services[indexPath.row].serviceDescription
                    //CreateJob.shared().serviceImage = dataSource.services[indexPath.row].serviceImage
                    
                    //SubServicesViewController data
                    CreateJob.shared().subServiceId = result.subServiceId
                    //CreateJob.shared().subServiceTypeId = plan.id
                    
                    //CreateJob.shared().subServiceId = self.service.subServices[currentSubService].id
                    //CreateJob.shared().subServiceTypeId = plan.id
                    
                    
                    
                    
                } else {
                    //CategoriesViewController data
                    CreateJob.shared().isJobOfferedFor = 1
                    CreateJob.shared().serviceName = result.serviceName
                    CreateJob.shared().subServiceId = result.subServiceId
                    
                }

                let date = Date(timeIntervalSince1970: result.jobStartTime)
                let dateFormatter = DateFormatter()
                dateFormatter.timeStyle = DateFormatter.Style.medium //Set time style
                dateFormatter.dateStyle = DateFormatter.Style.medium //Set date style
                dateFormatter.timeZone = .current
                let localDate = dateFormatter.string(from: date)
                
                let weekDay = date.getDayOfWeekFC() ?? 0
                CreateJob.shared().weekDay = weekDay - 1
                let splitTimeZone = String(describing: TimeZone.current).components(separatedBy: " ")
                CreateJob.shared().timeZone =  splitTimeZone[0]
                
                CreateJob.shared().descriptionText = result.workDescription
                
                
                if result.memberId == "" {
                    
                    CreateJob.shared().serviceFor = 0
                    CreateJob.shared().memberId = ""
                    
                } else {
                    CreateJob.shared().serviceFor = 1
                    CreateJob.shared().memberId = result.memberId
                    
                }
                
                CreateJob.shared().jobStartTime = result.jobScheduleTime
                CreateJob.shared().isJObDurationSure = !self.notSure
                
                self.loadData()
            }
        }
    }
    
    private func loadData() {
        
        _ = self.dataSource.spList.map({$0.isSelected = false})
        
        guard !isLoading else { return }
        isLoading = true
        
        self.dataSource.getSPList(viewController: self, offset: offset, type: moverType.rawValue) { (result, error) in
            
            if error == nil {
                self.handleResponse(result: result, error: error)
            }
        }
    }
    
    func handleResponse(result: SPList, error: NSError?) {
        isLoading = false
        
        if error == nil {
            self.tableView.backgroundView = nil
            
            if result.spList.count == 0 && self.offset == 0 {
                self.dataSource = Mapper<SPList>().map(JSON: [:])!
                
                if moverType == .company {
                    Utility.emptyTableViewMessageWithImage(image: #imageLiteral(resourceName: "no_Worker"), message: "No company available.", viewController: self, tableView: self.tableView)
                    
                } else {
                    Utility.emptyTableViewMessageWithImage(image: #imageLiteral(resourceName: "no_Worker"), message: "No Pro available.", viewController: self, tableView: self.tableView)
                }
                
            } else if self.dataSource.spList.count > 0 && self.offset > 0 {
                self.dataSource.spList.append(contentsOf: result.spList)
                
            } else {
                self.dataSource = result
            }
            
            if result.spList.count > 0 {
                self.offset += kOffSet
            }
            
            /*
            _ = self.dataSource.spList.map({ (sp) -> Void in
                sp.isSelected = CreateJob.shared().worker.id == sp.id
            })
            *///
            //DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                self.tableView.reloadData()
            //}
            
        }
    }
    
    private func isValid() -> Bool {
        
        guard self.dataSource.spList.filter({$0.isSelected}).count > 0 else {
            NSError.showErrorWithMessage(message: "Select a Pro!", viewController: self)
            return false
        }
        
        if UserDefaults.standard.bool(forKey: kIsGuestUserLoggedIn) {
            NSError.showErrorWithMessage(message: "Please sign up or sign in to use this feature!", viewController: self)
            return false
        }
    
        return true
    }
}

extension SuggestedMoversListViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return dataSource.spList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let sp = dataSource.spList[indexPath.row]
        let cell = WorkerTableViewCell.cellForRow(for: tableView, at: indexPath)
        cell.checkBoxButton.isHidden = moverType == SuggestedMoverType.company
        cell.checkBoxSelectionButton.addTarget(self, action: #selector(checkBoxButtonTapped(_:)), for: .touchUpInside)
        cell.checkBoxSelectionButton.tag = indexPath.row
        cell.checkBoxButton.isSelected = sp.isSelected

        cell.nameLabel.text = sp.name
        cell.ratingView.settings.fillMode = .precise
        cell.ratingView.rating = sp.avgRating
        cell.ratingLabel.text = "\(sp.avgRating)"
        cell.jobDoneLabel.text = "\(sp.spJobCompletedCount)"

        if moverType == .company {
            cell.distanceTitleLabel.text = "Service Providers"
            cell.distanceLabel.text = "\(sp.numberOfEmployees)"

        } else {
            cell.distanceTitleLabel.text = "Away"
            cell.distanceLabel.text = sp.distanceAway
        }
        //////////
        
         
        let secturedURL = AWSService().getPreSignedURL(S3DownloadKeyName: sp.profileImage.replacingOccurrences(of: kS3Prefix, with: ""))
        
        if let url = URL(string: secturedURL) {
            cell.profileImageView.setImage(withUrl: url, andPlaceholder: #imageLiteral(resourceName: "image_placer"))
        } else {
            cell.profileImageView.image = #imageLiteral(resourceName: "image_placer")
        }
        
        /*
        if let url = URL(string: sp.profileImage) {
            cell.profileImageView.setImage(withUrl: url, andPlaceholder: #imageLiteral(resourceName: "image_placer"))

        } else {
            cell.profileImageView.image = #imageLiteral(resourceName: "image_placer")
        }
        */
        //////////
        cell.priceLabel.text = " " + sp.serviceHourRate.stringFormate() + " "
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        if moverType == .company {
            
            let suggestedMoversListViewController = SuggestedMoversListViewController()
            suggestedMoversListViewController.addCustomBackButton(isLargeNavigation: true)
            CreateJob.shared().merchantId = self.dataSource.spList[indexPath.row].userId
            suggestedMoversListViewController.merchantId = self.dataSource.spList[indexPath.row].userId
            suggestedMoversListViewController.moverType = .companyMover
            self.navigationController?.pushViewController(suggestedMoversListViewController, animated: true)
            
        } else {
            let workerProfileViewController = WorkerProfileViewController()
            workerProfileViewController.spId = self.dataSource.spList[indexPath.row].id
            workerProfileViewController.serviceHourlyRate = dataSource.spList[indexPath.row].serviceHourRate
            workerProfileViewController.jobCount = dataSource.spList[indexPath.row].spJobCompletedCount
            
            
            _ = self.dataSource.spList.map({$0.isSelected = false})
            guard let cell = tableView.cellForRow(at: IndexPath(row: indexPath.row, section: 0)) as? WorkerTableViewCell else { return }
            
            
            
            cell.checkBoxButton.isSelected = true
            self.dataSource.spList[indexPath.row].isSelected = cell.checkBoxButton.isSelected
            CreateJob.shared().worker = self.dataSource.spList[indexPath.row]
            CreateJob.shared().selectedSp = self.dataSource.spList[indexPath.row]
            
            
            
            if CreateJob.shared().merchantId != self.dataSource.spList[indexPath.row].id {
                CreateJob.shared().stylePreferenceImage = ""
            }
            CreateJob.shared().merchantId = self.dataSource.spList[indexPath.row].userId
            
            //self.tableView.reloadData()
            
            
            workerProfileViewController.addCustomBackButton(isLargeNavigation: true)
            self.navigationController?.pushViewController(workerProfileViewController, animated: true)
        }
    }
    
    // MARK: - UIScrollView Delegate
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        
        if ((tableView.contentOffset.y + tableView.frame.size.height) >= tableView.contentSize.height) {
            
            if dataSource.spList.count < dataSource.totalCount {
                loadData()
            }
        }
    }
}

extension SuggestedMoversListViewController: FilterAppliedViewControllerDelegate {
    func didFilterApplied() {
        
        isFromFilterScreenApplied = true
        offset = 0
        dataSource.spList.removeAll()
        loadData()
    }
    
    
}

