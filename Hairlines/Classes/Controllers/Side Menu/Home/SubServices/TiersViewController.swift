//
//  TiersViewController.swift
//  Hairlines
//
//  Created by Moin on 05/01/2026.
//  Copyright © 2026 HareCut. All rights reserved.
//

import UIKit
import ObjectMapper

class TiersViewController: UIViewController {
    
    @IBOutlet weak var tableView: UITableView!
    
    var data : [Tier] = [] {
        didSet {
            tableView.reloadData()
        }
    }
 
    let cleanerType = UserDefaults.standard.integer(forKey: "CleanerRequestType")


    override func viewDidLoad() {
        super.viewDidLoad()
        
        setUPNavigationbar(title: "Tiers", detail: "", viewController: self)
        
        getTiersApi(type: cleanerType)
    }


}


extension TiersViewController: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        return data.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = ServiceTypeTableViewCell.cellForTableView(tableView: tableView, atIndexPath: indexPath)
        let data = data[indexPath.row]
        
        cell.serviceTitleLabel.text = data.name
        cell.serviceDetailLabel.text = ""
        
        cell.selectionStyle = .none

        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        let data = data[indexPath.row]
        UserDefaults.standard.set(data.id, forKey: "TiersId")
        let userJobDetailViewController = UserJobDetailViewController()
        userJobDetailViewController.addCustomBackButton(isLargeNavigation: true)
        userJobDetailViewController.tierId = data.id
        userJobDetailViewController.isComeTier = true
        self.navigationController?.pushViewController(userJobDetailViewController, animated: true)
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 150
    }
    

}

extension TiersViewController {
    
    func getTiersApi(type: Int) {
        
        APIClient.shared.getTiers(type: type) { (result, error) in

                Utility.hideLoading(viewController: self)

            if error != nil {
                error?.showErrorBelowNavigation(viewController: self)

            } else {
//                print(result)
                do {
                    let jsonData = try JSONSerialization.data(withJSONObject: result, options: [])
                    let tiers = try JSONDecoder().decode([Tier].self, from: jsonData)
                    
                    self.data = tiers

                    let tierNames = tiers.map { $0.name }
                    print(tierNames)

                } catch {
                    print("Decoding error:", error)
                }

                
            }
        }
    }
}
