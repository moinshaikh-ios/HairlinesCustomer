//
//  MyOrdersListingViewController.swift
//  RunnahScreens
//
//  Created by Umair Afzal on 17/05/2018.
//  Copyright © 2018 MobInspire. All rights reserved.
//

import UIKit
import ObjectMapper
import SlideMenuControllerSwift

class MyOrdersListingViewController: UIViewController {

    // MARK: - Variabels & Constants

    @IBOutlet weak var tableView: UITableView!
    
    var dataSource = Mapper<Jobs>().map(JSON: [:])!
    var offSet = 0
    var pastOffset = 0
    var lastFetchedCount: Int = 0
    var lastFetchedCountForPastOrders: Int = 0
    var isLoading = false
    var isPastLoading = false
    var isFirstLoad = true
    var isPastOrder = false
    let dateFormatter = DateFormatter()


    // MARK: - UIViewController Method

    override func viewDidLoad() {
        super.viewDidLoad()
        self.tableView.contentInset = UIEdgeInsets(top: 12, left: 0, bottom: 0, right: 0)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        ///setupLargeNavigationbar(title: "Appointment", detail: "", icon: nil)
        setUPNavigationbar(title: "Appointment".localized, detail: "", viewController: self)
        setupUIViewController()
        loadData()
    }

    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
    }
    
    // MARK: - private Methods
    
    func setupUIViewController() {
        let appDelegate = UIApplication.shared.delegate as! AppDelegate
        appDelegate.delegate = self
        tableView.backgroundView = UIView()
        self.pastOffset = 0
        self.offSet = 0
        
        dateFormatter.dateFormat = "hh:mm a, dd-MM-yyyy"
        dateFormatter.locale = Locale.current
        dateFormatter.timeZone = TimeZone(identifier: TimeZone.current.identifier)
    }
    
    func loadData() {
        var listType = 1

        if isPastOrder {

            if isPastLoading {
                return
            }

            if pastOffset == 0 {
                Utility.showListLoading(viewController: self)

            } else {
                self.tableView.tableFooterView = Utility.showLazyLoading()
                self.tableView.setContentOffset(CGPoint(x: 0, y: (self.tableView.contentSize.height - self.tableView.frame.size.height)), animated: true)
            }
            listType = 2
            isPastLoading = true

        } else {

            if isLoading {
                return
            }

            if offSet == 0 {
                Utility.showListLoading(viewController: self)

            } else {
                self.tableView.tableFooterView = Utility.showLazyLoading()
                self.tableView.setContentOffset(CGPoint(x: 0, y: (self.tableView.contentSize.height - self.tableView.frame.size.height)), animated: true)
            }
            listType = 1
            isLoading = true
        }

        APIClient.shared.getJobs(listType: listType, offset: offSet) { (result, error) in
            Utility.hideListLoading(viewController: self)
            self.isFirstLoad = false
            self.tableView.tableFooterView = nil

            if self.isPastLoading {
                self.isPastLoading = false

            } else {
                self.isLoading = false
            }

            if error != nil {
                error?.showErrorBelowNavigation(viewController: self)

            } else {

                if let data = Mapper<Jobs>().map(JSONObject: result) {
                    
                        if self.offSet == 0 {
                            self.dataSource = data

                        } else {
                            self.dataSource.jobList.append(contentsOf: data.jobList)
                        }

                        if data.jobList.count > 0 {
                            self.offSet += kOffSet
                        }
                        self.lastFetchedCount = data.jobList.count

                    self.tableView.reloadData()
                }
            }
        }
    }
    
    func handleSocketEvents(data: UserPushNotitfication) {

    }
}

extension MyOrdersListingViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        if dataSource.jobList.count > 0 || isFirstLoad {
           tableView.backgroundView = UIView()
            return dataSource.jobList.count
         }
        let message = isPastOrder ? "You have no past Appointment.".localized : "You have no scheduled Appointment.".localized
        Utility.emptyTableViewMessageWithButton(message: message, viewController: self, tableView: tableView, buttonTitle: "Schedule an Appointment".uppercased(), showImage: true, image: #imageLiteral(resourceName: "no_job"))
        return 0
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = JobsTableViewCell.cellForTableView(at: tableView, indexPath: indexPath)
        let job = dataSource.jobList[indexPath.row]
        cell.nameLabel.text = job.name
        cell.ratingView.settings.fillMode = .precise
        cell.ratingView.rating = job.avgRating
        cell.ratingLabel.text = job.avgRating.stringFormate(withCurrency: false)
        
        if job.serviceName == "" {
            cell.jobNameLabel.text = "Consult Pro"
            
        } else {
            cell.jobNameLabel.text = job.serviceName
        }
        
        
        let date = Date(timeIntervalSince1970: job.jobStartTime)
        cell.statusLabel.text = kSpJobStatuses[job.spJobStatus]
        
        if job.spJobStatus == 8 || job.spJobStatus == 9 || job.spJobStatus == 10 {
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.01) {
                cell.statusLabel.backgroundColor = .systemRed
            }
            
        } else {
            cell.statusLabel.backgroundColor = UIColor.buttonPrimary()
        }
        
        cell.jobTimeLabel.text = job.jobStartTime.timeStringFromUnixTime(dateFormatter: self.dateFormatter)//dateFormatter.string(from: date)
        cell.jobAddressLabel.text = job.primaryAddress
        cell.priceLabel.text = job.subServiceTypeRate.stringFormate(withCurrency: true)
        //cell.priceLabel.isHidden = true
        
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        if dataSource.jobList[indexPath.row].spJobStatus == 8 || dataSource.jobList[indexPath.row].spJobStatus == 9 || dataSource.jobList[indexPath.row].spJobStatus == 10 {
            
            let jobDetail = Mapper<JobDetail>().map(JSONObject: [:])!
            
            jobDetail.getJobDetails(viewController: self, jobId: dataSource.jobList[indexPath.row].id) { (result, error) in
                
                if error == nil {
                    let jobRequestViewController = JobRequestViewController()
                    jobRequestViewController.dataSource = result
                    jobRequestViewController.delegate = self
                    
                    jobRequestViewController.modalPresentationStyle = .overCurrentContext
                    
                    self.present(jobRequestViewController, animated: true, completion: nil)
                }
            }
            
        } else {
            
            let jobDetailsViewController = JobDetailsViewController()
            jobDetailsViewController.addCustomBackButton(isLargeNavigation: true)
            jobDetailsViewController.serviceHourlyRate = dataSource.jobList[indexPath.row].serviceHourlyRate
            jobDetailsViewController.isPastJob = isPastOrder
            jobDetailsViewController.jobId = dataSource.jobList[indexPath.row].id
            self.navigationController?.pushViewController(jobDetailsViewController, animated: true)
        }
    }
    
    // MARK: - UIScrollView Delegate
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        
        if ((tableView.contentOffset.y + tableView.frame.size.height) >= tableView.contentSize.height) {
            
            if dataSource.jobList.count >= kOffSet && lastFetchedCount >= kOffSet {
                self.loadData()
            }
        }
    }
}

extension MyOrdersListingViewController: NoHelpMateViewDelegate {
    
    func didTapRequestToAdminButton() {
        
        if let rootVC = UIApplication.shared.keyWindow?.rootViewController {
            
            if rootVC.isKind(of: SlideMenuController.self) {
                ((rootVC as! SlideMenuController).leftViewController as! SideMenuViewController).changeViewController(LoggedInLeftMenu.home)
            }
        }
    }
}

extension MyOrdersListingViewController: ApplicationMainDelegate {
    
    func didRecievejobTimeOutEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveNotificationFromAdminEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveAdminCompleteJobEvent(data: UserPushNotitfication) {
        didBecomeActive()
    }
    
    func didReceiveNewMessageEvent(message: Message) {
        didBecomeActive()
    }
    
    func didRecieveSpOfferAcceptedEvent(data: UserPushNotitfication) {
        didBecomeActive()
    }
    
    func didRecieveSpOfferRejectedEvent(data: UserPushNotitfication) {
        didBecomeActive()
    }
    
    func didRecieveSpOnWayEvent(data: UserPushNotitfication) {
        didBecomeActive()
    }
    
    func didRecieveSpArrivedEvent(data: UserPushNotitfication) {
       didBecomeActive()
    }
    
    func didRecieveSpStartJobEvent(data: UserPushNotitfication) {
        didBecomeActive()
    }
    
    func didRecieveSpCompleteJobEvent(data: UserPushNotitfication) {
        didBecomeActive()
    }
    
    func didRecieveSpCancelJobEvent(data: UserPushNotitfication) {
        didBecomeActive()
    }
    
    func didRecieveSpResumeJobEvent(data: UserPushNotitfication) {
        didBecomeActive()
    }
    
    func didRecieveSpPauseJobEvent(data: UserPushNotitfication) {
        didBecomeActive()
    }
    
    func didRecieveSpLocationTrackingEvent(data: UserPushNotitfication) {
       didBecomeActive()
    }
    
    func didRecieveSpAddLineItemEvent(data: UserPushNotitfication) {
        didBecomeActive()
    }
    func didRecieveSpConsultServiceEvent(data: UserPushNotitfication) {
        didBecomeActive()
    }
    
    func didRecieveSpDeleteLineItemEvent(data: UserPushNotitfication) {
        didBecomeActive()
    }
    func didRecieveSpUpdateLineItemEvent(data: UserPushNotitfication) {
        didBecomeActive()
    }
    
    
    func didBecomeActive() {
        self.pastOffset = 0
        self.offSet = 0
        loadData()
    }
}


extension MyOrdersListingViewController: JobRequestViewControllerDelegate {
    
    func jobRequestPopUpDidDismiss(data: JobDetail) {
        
        CreateJob.destroy()
        CreateJob.shared().descriptionText = data.workDescription
        CreateJob.shared().jobId = data.jobId
        
        CreateJob.shared().subServiceTypeId = data.subserviceTypeId
        CreateJob.shared().serviceName = data.serviceName
        CreateJob.shared().serviceImage = data.serviceImage
        
        CreateJob.shared().primaryAddress = data.primaryAddress
        CreateJob.shared().streetAddressLine1 = data.streetAddressLine1
        CreateJob.shared().streetAddressLine2 = data.streetAddressLine2
        CreateJob.shared().city = data.city
        CreateJob.shared().state = data.state
        CreateJob.shared().country = data.country
        
        CreateJob.shared().latitude = data.destinationLat
        CreateJob.shared().longitude = data.destinationLong
        CreateJob.shared().isOldJob = true
        
        if let index = dataSource.jobList.index(where: {$0.id == data.jobId}) {
            CreateJob.shared().serviceHourlyRate = dataSource.jobList[index].serviceHourlyRate
        }
        
        //let userJobDetailViewController = UserJobDetailViewController()
        //userJobDetailViewController.addCustomBackButton(isLargeNavigation: true)
        //self.navigationController?.pushViewController(userJobDetailViewController, animated: true)
        
        let suggestedMoversViewController = SuggestedMoversViewController()
        suggestedMoversViewController.addCustomBackButton(isLargeNavigation: true)
        suggestedMoversViewController.jobId = CreateJob.shared().jobId
        self.navigationController?.pushViewController(suggestedMoversViewController, animated: true)
        
    }
}
