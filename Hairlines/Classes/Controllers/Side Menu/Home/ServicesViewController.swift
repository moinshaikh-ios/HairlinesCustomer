//
//  ServicesViewController.swift
//  Hairlines
//
//  Created by Akbar Khan on 18/09/2020.
//  Copyright © 2020 HareCut. All rights reserved.
//

import UIKit
import ObjectMapper


class ServicesViewController: UIViewController {
    
    // MARK: - Variables And Constants
    @IBOutlet weak var tableView: UITableView!
    let titleView = OldCategoryTitleView.instanceFromNib()
    
    
    var dataSource = Mapper<Services>().map(JSON: [:])!
    
    
    var offSet = 0
    var limit = 0
    
    var isShowLazyLoading = false
    var isLoading = false
    var isFirstLoad = true
    
    
    // MARK: - UIViewController Method
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setUpUIViewController()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        //CreateJob.shared().serviceTypeName.localized
        ///self.setupLargeNavigationbar(title: "Services".localized , detail: "", icon: nil)
        setUPNavigationbar(title: "Services".localized, detail: "", viewController: self)
    }
    
    func setUpUIViewController() {
        loadData()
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
    
}


extension ServicesViewController: UITableViewDelegate, UITableViewDataSource {
    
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
        
        
        if dataSource.services[indexPath.row].subServices.isEmpty {
            
            NSError.showErrorWithMessage(message: "There are no Sub Services.", viewController: self, type: .error)
            
            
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
