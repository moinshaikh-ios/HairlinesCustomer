//
//  AllRAtingsViewController.swift
//  TradesMen Worker
//
//  Created by Umer mac on 07/02/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit
import ObjectMapper
import AWSS3

class AllRAtingsViewController: UIViewController {

    //MARKS:- Variables & Constants
    
    @IBOutlet weak var tableView: UITableView!
    var offset = 0
    var limit = 10
    var dontLoadAgain = false
    var dataSource = Mapper<Ratings>().map(JSONObject: [:])!
    var spid = ""
    var isFirstLoad = true
    
    var isFromSPProfile = false

    override func viewDidLoad() {
        super.viewDidLoad()
        setUpUIViewController()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        ///self.setupLargeNavigationbar(title: "Ratings & Reviews", detail: "", icon: nil)
        setUPNavigationbar(title: "Ratings & Reviews".localized, detail: "", viewController: self)
    }
    
    func setUpUIViewController() {
        if isFromSPProfile {
            loadUserRating()
        } else {
            loadData()
        }
        
    }
    
    
    func loadUserRating() {
        dataSource.getRatings(spId: spid, offset: offset, viewController: self) { (result, error) in
            
            if error == nil {
                self.dataSource.ratings = result.ratings
                self.isFirstLoad = false
                self.tableView.reloadData()
            }
        }
        
    }
    
    func loadData() {
        dataSource.getUserRatings(offset: offset, viewController: self) { (result, error) in
            
            if error == nil {
                self.dataSource.ratings = result.ratings
                self.isFirstLoad = false
                self.tableView.reloadData()
            }
        }
        
    }

}

extension AllRAtingsViewController: UIScrollViewDelegate {
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        
        if self.tableView.contentOffset.y >= self.view.frame.size.height && offset != dataSource.ratings.count - 1 {
            // ScrollView is at top, Now call service to get previous messages
            if dataSource.ratings.count - 1 >= offset && !dontLoadAgain {
                offset = dataSource.ratings.count - 1
                loadData()
            }
            
        } else if self.tableView.contentOffset.y <= 0 {
            offset = 0
            loadData()
        }
    }
}

extension AllRAtingsViewController: UITableViewDataSource, UITableViewDelegate {
    
    //MARK:- UITableViewDataSource
    
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if dataSource.ratings.count == 0 && !isFirstLoad {
        Utility.emptyTableViewMessageWithImage(image: #imageLiteral(resourceName: "no_notification"), message: "No Ratings & Reviews found.", viewController: self, tableView: tableView)
            return 0
        }
        tableView.backgroundView = UIView()
       return dataSource.ratings.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        

                let cell = HelpMateRatingsTableViewCell.cellForTableView(tableView: tableView, atIndexPath: indexPath)
                let rating = dataSource.ratings[indexPath.row]
                
                let secturedURL = AWSService().getPreSignedURL(S3DownloadKeyName: rating.profileImage.replacingOccurrences(of: kS3Prefix, with: ""))

                
                if let url = URL(string: secturedURL) {
                    cell.profileImageView.af_setImage(withURL: url)
                }
                
                cell.userNameLabel.text = rating.name
                cell.ratingView.settings.fillMode = .precise
                cell.ratingView.rating = Double(rating.rating)
                cell.ratingLabel.text = String(format: "%.2f", rating.rating)
                cell.reviewLabel.text = rating.review
                return cell
    }

}
