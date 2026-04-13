//
//  RegionPopUpViewController.swift
//  GetTighenUp
//
//  Created by Zeshan Ahmad on 13/07/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit

class RegionPopUpViewController: UIViewController {

    @IBOutlet weak var locationsTableView: UITableView!
    
    @IBOutlet weak var backgroundView: UIView!
    var allLocations:[RegionSubModel] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.dismissOnTap()
        locationsTableView.tableFooterView = UIView()
        locationsTableView.delegate = self
        locationsTableView.dataSource = self
        // Do any additional setup after loading the view.
    }
    
    override func viewDidLayoutSubviews() {
        backgroundView.roundCorners(uiViewCorners: .top, radius: 20.0)
    }

    @IBAction func gotItButtonTapped(_ sender: UIButton) {
        self.dismiss(animated: true, completion: nil)
    }
    

}


extension RegionPopUpViewController: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        
        if allLocations.count == 0 {
            Utility.emptyTableViewMessage(message: "Service Not Available", viewController: self, tableView: self.locationsTableView)
            return 0
        }
        
        return 1
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
       return self.allLocations.count
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let locationCell = UITableViewCell()
        locationCell.selectionStyle = .none
        locationCell.textLabel?.font = UIFont.boldSystemFont(ofSize: 16.0)
        locationCell.textLabel?.text = "● " + allLocations[indexPath.row].locationName
        return locationCell
    }
}
