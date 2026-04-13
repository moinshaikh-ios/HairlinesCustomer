//
//  JobRejectedViewController.swift
//  GetTighenUp
//
//  Created by Razi Tiwana on 16/12/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit
import ObjectMapper

protocol RejectPopupViewControllerDelegate {
    func didTappedContinueButton(viewController: JobRejectedViewController)
}


class JobRejectedViewController: UIViewController {
    // MARK: - IBOutlets & Variables
    
    @IBOutlet weak var alertImageView: UIImageView!
    @IBOutlet weak var backgroundView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var detailLabel: UILabel!
    @IBOutlet weak var continueButton: GetTightButton!
    var delegate: RejectPopupViewControllerDelegate?
    var message = ""
    var flag = false
    var notSure = true
    // MARK: - UIViewController Methods
    
    var dataSource = Mapper<JobDetail>().map(JSONObject: [:])!
    var jobId = ""

    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupViewControllerUI()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        backgroundView.roundCorners(uiViewCorners: .top, radius: 2.0)
    }
    
    // MARK:- UIViewController Helper Methods
    
    func setupViewControllerUI() {
        detailLabel.text = message
        loadData()
    }
    
    

        func loadData() {
            
            dataSource.getJobDetails(viewController: self, jobId: jobId) { (result, error) in
                
                if error == nil {
                    self.dataSource = result
                    
                    //CategoriesViewController data
                    
                    CreateJob.shared().jobId = result.jobId
                    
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
                    
                    
                }
            }
        }
    
    func setupNavigationControllerUI() {
        
    }
    
    // MARK: - Selectors
    
    // MARK: - IBActions
    
    @IBAction func continueButtonTapped(_ sender: Any) {
        
        if !flag {
            self.dismiss(animated: true) {
//                successfulPopUp.dismiss(animated: true, completion: nil)
                //self.view.window?.rootViewController?.dismiss(animated: true, completion: nil)
                Utility.setupHomeViewController()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    self.delegate?.didTappedContinueButton(viewController: self)
                }
            }
        }
        
        
        //let suggestedMoversViewController = SuggestedMoversViewController()
        //suggestedMoversViewController.addCustomBackButton(isLargeNavigation: true)
        //self.navigationController?.pushViewController(suggestedMoversViewController, animated: true)
        
    }
    @IBAction func cancelButtonTapped(_ sender: Any) {
        flag = true
        CreateJob.destroy()
        Utility.setupHomeViewController()
        
        
    }
    
    // MARK: - Private Methods
    
}
