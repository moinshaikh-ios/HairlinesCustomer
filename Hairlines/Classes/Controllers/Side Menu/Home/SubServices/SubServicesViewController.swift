//
//  SubServicesViewController.swift
//  GetTighenUp
//
//  Created by Nemoo on 01/04/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit
import ObjectMapper
import AWSS3

class SubServicesViewController: UIViewController {
    
    
    //MARK: - IBOutlets, Variables & Constants
    
    @IBOutlet weak var tableContainerView: UIView!
    @IBOutlet weak var contentView: UIView!
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var collectionView : ScalingCarouselView!
    @IBOutlet weak var chooseButton : GetTightButton!
    @IBOutlet weak var serviceDetailtextView : UITextView!
    @IBOutlet weak var serviceTitleLabel : UILabel!
    
    
    var previousIndex = -1
    var service = Mapper<Service>().map(JSON: [:])!
    var serviceId = ""
//    var serviceName = ""
    var currentSubService = 0
    var desiredTableViewHeight : CGFloat = 0.0
    
    //MARK: - UIViewController Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupViewController()
        setupNavigationBarUI()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        ///setupLargeNavigationbar(title: CreateJob.shared().serviceName.localized, detail: "", icon: nil)
        setUPNavigationbar(title: CreateJob.shared().servicesName, detail: "", viewController: self)
        chooseButton.setup()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
//        tableContainerView.layer.applyShadow()
        tableContainerView.layer.borderWidth = 2
        tableContainerView.layer.borderColor = UIColor.clear.cgColor
    }
    
    //MARK: - UIViewController Helper Methods
    
    func setupViewController() {
        CreateJob.shared().subServiceTypeId = ""
        loadData()
    }
    
    func setupNavigationBarUI() {
        
    }
    //MARK: - Selectors
    
    //MARK: - IBActions
    
    @IBAction func didTapOnChoosButton(_ sender : UIButton) {
        
        if !Connectivity.isConnectedToInternet
        {
            NSError.showErrorWithMessage(message: "No network found", viewController: self)
            return
        }
        
        self.service.subServices[currentSubService].serviceInfo[0].isSelected = true
        
        var subServicePlan: SubServiceInfo?
        
        for subServices in service.subServices {
            if let servicePlan = subServices.serviceInfo.filter({$0.isSelected}).first {
                subServicePlan = servicePlan
                break
            }
        }
        
        guard let plan = subServicePlan else {
            NSError.showErrorWithMessage(message: "Select service plan.", viewController: self)
            return
        }
        
        CreateJob.shared().subServiceName = self.service.subServices[currentSubService].subServiceName
        CreateJob.shared().subServiceId = self.service.subServices[currentSubService].id
        CreateJob.shared().subServiceTypeId = plan.id
        
        
        
        let userJobDetailViewController = UserJobDetailViewController()
        userJobDetailViewController.addCustomBackButton(isLargeNavigation: true)
        self.navigationController?.pushViewController(userJobDetailViewController, animated: true)
    }
    
    //MARK: - Private Methods
    
    func loadData() {
        
        Utility.showLoading(viewController: self)
        
        APIClient.shared.getAllSubServices(serviceId: serviceId) { (response, error) in
            Utility.hideLoading(viewController: self)
            
            if error != nil {
                error?.showErrorBelowNavigation(viewController: self)
                
            } else {
                
                if let data = Mapper<Service>().map(JSONObject: response) {
                    self.service = data
                    self.collectionView.dataSource = self
                    self.currentSubService = 0
                    self.previousIndex = 0
                    self.collectionView.reloadData()
                    self.updateText()
                } else {
                    Utility.emptycollectionViewMessageWithImage(message: "No Services Found", collectionView: self.collectionView)
                }
            }
        }
    }
    
    func updateText() {
        
        if self.service.subServices.count > currentSubService {
            let subService = self.service.subServices[currentSubService]
            
            serviceTitleLabel.text = subService.serviceName
            serviceDetailtextView.text = subService.serviceDescription
        }
    }
    
}

//extension SubServicesViewController : UITableViewDelegate , UITableViewDataSource {
//
//    // MARK: - UITableView Delegate and Datasource
//
//    func numberOfSections(in tableView: UITableView) -> Int {
//        return 1
//    }
//
//    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
//        return service.subServices[currentSubService].serviceInfo.count
//    }
//
//    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
//        let cell = ServiceInfoTableViewCell.cellForTableView(at: tableView, indexPath: indexPath)
//
//        let serviceInfo = service.subServices[currentSubService].serviceInfo[indexPath.row]
//        cell.infoLabel.text = serviceInfo.name
//
//        if serviceInfo.isSelected {
//            cell.checkmarkImageView.image = #imageLiteral(resourceName: "checkbox_checked copy")
//        } else {
//            cell.checkmarkImageView.image = #imageLiteral(resourceName: "checkbox copy")
//        }
//
//        if serviceInfo.hasDuration {
//            cell.durationLabel.text = "\u{2022} \(serviceInfo.duration) \(serviceInfo.durationUnit)"
//            cell.durationLabel.isHidden = false
//        } else {
//            cell.durationLabel.isHidden = true
//
//        }
//        return cell
//    }
//
//    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
//        _ = service.subServices.map({$0.serviceInfo.map({$0.isSelected = false})})
//    service.subServices[currentSubService].serviceInfo[indexPath.row].isSelected = !service.subServices[currentSubService].serviceInfo[indexPath.row].isSelected
//        tableView.reloadData()
//    }
//}

extension SubServicesViewController : UICollectionViewDelegate , UICollectionViewDataSource , UICollectionViewDelegateFlowLayout {
    
    //MARK: - CollectionViewDelegate and DataSource
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return service.subServices.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell = CarouselCollectionViewCell.cellForCollectionView(collectionView: collectionView, atIndexPath: indexPath)
        let subService = service.subServices[indexPath.item]
        cell.serviceTitleLabel.text = subService.serviceName
        cell.subServiceImageView.image=nil
        
        let secturedURL = AWSService().getPreSignedURL(S3DownloadKeyName: subService.subServiceImage.replacingOccurrences(of: kS3Prefix, with: ""))
        print("secturedURL: ", secturedURL)
        
        if let url = URL(string: secturedURL) {
            cell.subServiceImageView.contentMode = .scaleAspectFit
            cell.subServiceImageView.setImage(inCollectionCell: cell, withUrl: url, placeholder: nil)
        }
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        
        return 0
    }
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        
        //        if scrollView != tableView {
        guard let index = collectionView.currentCenterCellIndex else { return  }
        currentSubService = index.item
        updateText()
//        }
    }
}

