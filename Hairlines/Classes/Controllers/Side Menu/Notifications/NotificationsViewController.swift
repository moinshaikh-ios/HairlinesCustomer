//
//  NotificationsViewController.swift
//  Boon4
//
//  Created by Mac on 19/09/2018.
//  Copyright © 2018 UmairAFzal. All rights reserved.
//

import UIKit
import ObjectMapper

class NotificationsViewController: UIViewController,UIScrollViewDelegate {

    //MARK:- Variables & Constants
    
    @IBOutlet weak var tableView: UITableView!
    var dataSource = Mapper<Notifications>().map(JSONObject: [:])!
    var offset = 0
    var limit = 10
    var language = [String:String]()
    let menuButton: UIButton = UIButton (type: UIButton.ButtonType.custom)
    var isLoading = false
    
    //MARK:- UIViewController Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.layoutIfNeeded()
        setupNavigationControllerUI()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        ///setupLargeNavigationbar(title: "Notifications".localized, detail: "", icon: nil)
        setUPNavigationbar(title: "Notifications".localized, detail: "", viewController: self)
        loadData()
    }
    
    //MARK:- UIViewController Helper Methods
    
    func setupNavigationControllerUI() {
        
        menuButton.setImage(#imageLiteral(resourceName: "btn_options"), for: .normal)
        menuButton.addTarget(self, action: #selector(self.menuButtonTapped(button:)), for: UIControl.Event.touchUpInside)
        menuButton.frame = CGRect(x: 0, y: 0, width: 30, height: 30)
        let rightBarButton = UIBarButtonItem(customView: menuButton)
        navigationItem.rightBarButtonItem = rightBarButton
    }
    
    func loadData() {
        
        if isLoading {
            return
        }
        
        isLoading = true
        
        dataSource.loadData(viewController: self, offset: offset) { (result, error) in
            
            self.isLoading = false
            
            if error == nil {

                if result.formattedNotifications.count == 0 && self.dataSource.formattedNotifications.count == 0 {
                    Utility.emptyTableViewMessageWithImage(image: #imageLiteral(resourceName: "no_notification"), message: "You have no notifications right now!", viewController: self, tableView: self.tableView)
                    self.menuButton.isHidden = true
                    return
                }
                self.menuButton.isHidden = false
                self.tableView.backgroundView = nil

                if self.offset == 0 {
                    self.dataSource.formattedNotifications = result.formattedNotifications
                    self.offset = self.dataSource.formattedNotifications.count
                    self.tableView.reloadData()

                } else {
                    //self.offset = result.formattedNotifications.count
                    self.dataSource.formattedNotifications.append(contentsOf: result.formattedNotifications)
                    self.offset = self.dataSource.formattedNotifications.count
                    self.tableView.reloadData()

                }
            }
        }
    }
    
    // MARK: - Selectors
    
    @objc func menuButtonTapped(button: UIButton) {
        
        let alert = UIAlertController.init(title:"Choose Action".localized, message: "", preferredStyle: UIAlertController.Style.actionSheet)

        let readAll = UIAlertAction(title:"Read All".localized, style: UIAlertAction.Style.default) { (action) in

            self.readAllNotifications()
        }

        let deleteAll = UIAlertAction(title:"Delete All".localized, style: UIAlertAction.Style.default) { (action) in
            //self.deleteAllNotifications()
             self.showAlert(message:"All the notifications will be deleted".localized)
        }

        let cancelAction = UIAlertAction(title:"Cancel".localized, style: UIAlertAction.Style.cancel)

        alert.addAction(readAll)
        alert.addAction(deleteAll)
        alert.addAction(cancelAction)

        self.present(alert, animated: true, completion: nil)
    }
    
    func readAllNotifications() {
        // type 1 for updating read status for all notifications
        dataSource.actionOnNotification(viewController: self, type: 1, completionBlock: { (result, error) in

            if error == nil {
                self.offset = 0
                self.loadData()
            }
        })
    }
    
    func deleteAllNotifications() {
        // type 2 for archiving/deleting all previous notifications
        dataSource.actionOnNotification(viewController: self, type: 2, completionBlock: { (result, error) in

            if error == nil {
                self.offset = 0
                self.loadData()
            }
        })
    }
    
    func showAlert(message: String) {

        let alertController = UIAlertController (title: "HairLines", message: message, preferredStyle: .alert)

        let settingsAction = UIAlertAction(title: "Okay".localized, style: .default) { (_) -> Void in
            self.deleteAllNotifications()
        }
        alertController.addAction(settingsAction)
        let cancelAction = UIAlertAction(title: "Cancel".localized, style: .default, handler: nil)
        alertController.addAction(cancelAction)

        present(alertController, animated: true, completion: nil)
    }
    
    //MARK:- ScrollView Delegate
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        
        if self.tableView.contentOffset.y <= 0  {
            offset = 0
            loadData()
            
        } else if ((tableView.contentOffset.y + tableView.frame.size.height) >= tableView.contentSize.height) {
           // offset = offset + limit
            if limit >= 10 {
                loadData()
            }
        }
    }
}

extension NotificationsViewController: UITableViewDataSource, UITableViewDelegate {
    
    // MARK: - UITableView DataSource
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return dataSource.formattedNotifications.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = NotificationTableViewCell.cellForTableView(tableView: tableView)
        
        
        let secturedURL = AWSService().getPreSignedURL(S3DownloadKeyName: dataSource.formattedNotifications[indexPath.row].image.replacingOccurrences(of: kS3Prefix, with: ""))
        
        if let url = URL(string: secturedURL) {
            cell.profileImageView.setImage(inTableCell: cell, withUrl: url, placeholder: nil)
        }
        cell.notificationDetailLabel.attributedText = dataSource.formattedNotifications[indexPath.row].message.htmlToAttributedString!
        cell.dateTimeLabel.text = dataSource.formattedNotifications[indexPath.row].timePassed

        if !dataSource.formattedNotifications[indexPath.row].isRead {
            cell.contentView.backgroundColor = #colorLiteral(red: 0.9803921569, green: 0.9607843137, blue: 0.9607843137, alpha: 1)
        } else {
            cell.contentView.backgroundColor = .white
        }
        return cell
    }
    
    // MARK: - UITableView Delegate
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        
            
            if !dataSource.formattedNotifications[indexPath.row].isRead {
                SocketIOManager.sharedInstance.markNotificationAsRead(notificationId: dataSource.formattedNotifications[indexPath.row].notificationId)
                dataSource.formattedNotifications[indexPath.row].isRead = true
                tableView.reloadData()
            }
        if dataSource.formattedNotifications[indexPath.row].notificationType != 11 {
            if dataSource.formattedNotifications[indexPath.row].shouldNavigate {
                let jobDetailsViewController = JobDetailsViewController()
                jobDetailsViewController.jobId =  dataSource.formattedNotifications[indexPath.row].jobId
                jobDetailsViewController.addCustomBackButton(isLargeNavigation: true)
                self.navigationController?.pushViewController(jobDetailsViewController, animated: true)
            }
            
        }
        
        
    }
}

