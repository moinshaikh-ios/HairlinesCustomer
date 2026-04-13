//
//  CleanerRequiredViewController.swift
//  Hairlines
//
//  Created by Moin on 05/01/2026.
//  Copyright © 2026 HareCut. All rights reserved.
//

import UIKit

class CleanerRequiredViewController: UIViewController {
    
    @IBOutlet weak var tableView: UITableView!
    
    let data = [CleanerRequiredData(name: "1 Cleaner",value: 1),
                CleanerRequiredData(name: "Team of 2",value: 2),
                CleanerRequiredData(name: "Team of 3",value: 3),
                ]
                    
    struct CleanerRequiredData {
        var name:String
        var value:Int
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        
        setUPNavigationbar(title: "Cleaner Required", detail: "", viewController: self)
    }


}


extension CleanerRequiredViewController: UITableViewDelegate, UITableViewDataSource {
    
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
        UserDefaults.standard.set(data.value, forKey: "CleanerRequestType")
        
        let subServiceVC = TiersViewController()
        subServiceVC.addCustomBackButton(isLargeNavigation: true)
        self.navigationController?.pushViewController(subServiceVC, animated: true)
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 150
    }
    

}
