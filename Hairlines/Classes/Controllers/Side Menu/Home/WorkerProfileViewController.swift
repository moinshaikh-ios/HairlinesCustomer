//
//  WorkerProfileViewController.swift
//  TradesMen
//
//  Created by Umer mac on 25/02/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit
import ObjectMapper
import AWSS3

class WorkerProfileViewController: UIViewController {
    
    //MARKS:- variables & Constants
    @IBOutlet weak var tableView: UITableView!
    
    let profileTableViewCell = WorkerProfileInfoTableViewCell.instanceFromNib()
    let jobDetailsCell = JobDetailsTableViewCell.instanceFromNib()
    let jobToolsCell = JobDetailsTableViewCell.instanceFromNib()
    let referenceImageCell = ReferenceImageTableViewCell.instanceFromNib()
    var spId = ""
    var jobCount = 0
    var serviceHourlyRate = 0.0
    var isFirsLoad = true
    var imagesURL = [String]()
    var dataSource = Mapper<SPProfile>().map(JSONObject: [:])!
    
    @IBOutlet weak var referenceImagePreview: UIView!
    @IBOutlet weak var referenceImageView: UIImageView!
    //MARKS:- UIViewController Methods

    override func viewDidLoad() {
        super.viewDidLoad()
        setUpUIViewController()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.removeLargeNavigationBar()
        ///setupLargeNavigationbar(title: "Barber profile".localized, detail: "", icon: nil)
        setUPNavigationbar(title: "Pro Profile".localized, detail: "", viewController: self)
    }
    
    func setUpUIViewController() {
        jobDetailsCell.viewJobDescriptionButton.isHidden = true
        jobDetailsCell.viewDescriptionButtonHeight.constant = 0
        jobDetailsCell.editButton.isHidden = true
        
        jobToolsCell.viewDescriptionButtonHeight.constant = 0
        jobToolsCell.editButton.isHidden = true
        jobToolsCell.viewJobDescriptionButton.isHidden = true
        
        loadData()
    }
    
    func loadData() {
        dataSource.getSPProfile(userId: spId, viewController: self) { (result, error) in
            self.isFirsLoad = false
            
            if error == nil {
                self.dataSource = result
                self.profileTableViewCell.descriptionLabel.text = result.gender
                
                let secturedURL = AWSService().getPreSignedURL(S3DownloadKeyName: result.profileImage.replacingOccurrences(of: kS3Prefix, with: ""))

                
                if let url = URL(string: secturedURL) {
                    self.profileTableViewCell.profileImageView.setImage(inTableCell: self.profileTableViewCell, withUrl: url, placeholder: nil)
                }
                for i in 0..<self.dataSource.referenceImages.count {
                    
                    if self.dataSource.referenceImages[i] != "" {
                        self.imagesURL.append(self.dataSource.referenceImages[i])
                    }
                }
                
                //self.profileTableViewCell.hourlyRateLabel.text = self.serviceHourlyRate.stringFormate()
                self.profileTableViewCell.jobsCountLabel.text = "\(self.jobCount)"
                self.profileTableViewCell.ratingLabel.text = result.avgRating.stringFormate(withCurrency: false)
                self.profileTableViewCell.nameLabel.text = result.name
                
                self.jobDetailsCell.titleLabel.text = "Offered Services".localized
                
                
                let secturedServicesURL = AWSService().getPreSignedURL(S3DownloadKeyName: result.services[0].serviceImage.replacingOccurrences(of: kS3Prefix, with: ""))
                
                if let serviceUrl = URL(string: secturedServicesURL) {
                    self.jobDetailsCell.serviceImageView.setImage(inTableCell: self.jobDetailsCell, withUrl: serviceUrl, placeholder: nil)
                    
                    self.jobDetailsCell.headingLabel.text = result.services[0].serviceName
                    self.jobDetailsCell.descriptionLabel.text = result.services[0].serviceDescription
                }
                
                
                self.jobToolsCell.serviceImageView.image = #imageLiteral(resourceName: "icon_scissor_circle")
                self.jobToolsCell.titleLabel.text = "Tools & Equipment".localized
                
                var toolsString = ""
                for tool in result.tools {
                     toolsString = toolsString + "●  " + tool + "\n"
                }
                    
                self.jobToolsCell.headingLabel.text = "Service Tools"
                self.jobToolsCell.descriptionLabel.text = String(toolsString.dropLast())
                
                
                self.tableView.reloadData()
            }
        }
    }
    
    
    @IBAction func referenceImageCrossButtonTapped(_ sender: Any) {
        
    }
    
    
    @IBAction func selectWorkerButtonTapped(_ sender: Any) {
        
        let jobSummaryViewController = JobSummaryViewController()
        jobSummaryViewController.addCustomBackButton(isLargeNavigation: true)
        self.navigationController?.pushViewController(jobSummaryViewController, animated: true)
        
    }
    
}

extension WorkerProfileViewController: UITableViewDataSource, UITableViewDelegate {
    
    //MARKS:- UITableView DataSource Methods
    
    func numberOfSections(in tableView: UITableView) -> Int {
        
        if self.isFirsLoad {
            return 0
        }
       return dataSource.ratingAndReview.count > 0 ? 5 : 4
       //return 2
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return  1
        } else if section == 1 {
            return dataSource.services.count
        } else if section == 2 {
            return 1
        } else if section == 3 {
            return 1
        } else {
            return dataSource.ratingAndReview.count >= 2 ? 3 : dataSource.ratingAndReview.count
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        if indexPath.section == 0 {
            return profileTableViewCell
        } else if indexPath.section == 1 {
            
            if indexPath.row == 0 {
                return jobDetailsCell
            } else {
                
                let cell =  JobDetailsTableViewCell.cellForTableView(at: tableView, indexPath: indexPath)
                let service = dataSource.services[indexPath.row]
                
                cell.titleLabel.text = ""
                cell.editButton.isHidden = true
                cell.viewJobDescriptionButton.isHidden = true
                cell.viewDescriptionButtonHeight.constant = 0
                
                let secturedURL = AWSService().getPreSignedURL(S3DownloadKeyName: service.serviceImage.replacingOccurrences(of: kS3Prefix, with: ""))
                
                if let serviceUrl = URL(string: secturedURL) {
                    cell.serviceImageView.setImage(inTableCell: self.jobDetailsCell, withUrl: serviceUrl, placeholder: nil)
                }
                
                cell.headingLabel.text = service.serviceName
                cell.descriptionLabel.text = service.serviceDescription
                
                
                
                
                return cell
                
            }
            
            
            
        } else if indexPath.section == 2 {
            return jobToolsCell
        } else if indexPath.section == 3 {
            referenceImageCell.referenceImages = imagesURL
            
            
            
            if imagesURL.isEmpty == true {
                referenceImageCell.referenceImagesDescLabel.isHidden = true
                referenceImageCell.collectionView.isHidden = true
            }
            
            
            return referenceImageCell
            
        } else {
            
            if indexPath.row == tableView.numberOfRows(inSection: 4) - 1 && dataSource.ratingAndReview.count >= 2 {
                
                let cell = ProductSectionHeaderTableViewCell.sectionHeaderCellForTableView(tableView: tableView)
                cell.sectionTitleLable.isHidden = true
                cell.viewAllButton.isHidden = false
                cell.delegate = self
                return cell
                
            } else {
                let cell = HelpMateRatingsTableViewCell.cellForTableView(tableView: tableView, atIndexPath: indexPath)
                let rating = dataSource.ratingAndReview[indexPath.row]

                let secturedURL = AWSService().getPreSignedURL(S3DownloadKeyName: rating.profileImage.replacingOccurrences(of: kS3Prefix, with: ""))
                
                if let url = URL(string: secturedURL) {
                    cell.profileImageView.setImage(inTableCell: cell, withUrl: url, placeholder: nil)
                }

                cell.userNameLabel.text = rating.name
                cell.ratingView.settings.fillMode = .precise
                cell.ratingView.rating = Double(rating.avgRating)
                cell.ratingLabel.text = "\(rating.avgRating)"
                cell.reviewLabel.text = rating.review
                return cell
            }
        }
    }
    
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 0 || section == 1 || section == 2 || section == 3 {
            return 0.0
        } else {
            return 50.0
        }
        
        //return section == 0 ? 0.0 : 50.0
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        
        if section == 0 || section == 1 || section == 2 || section == 3 {
            return UIView()
            
        } else {
            let cell = ProductSectionHeaderTableViewCell.sectionHeaderCellForTableView(tableView: tableView)
            cell.viewAllButton.isHidden = true
            cell.sectionTitleLable.isHidden = false
            return cell
        }
    }
    
    //MARKS:- UITableView Delegate Methods
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
    }
}

extension WorkerProfileViewController : ProductSectionHeaderTableViewCellDelegate {
    
    func viewAllButtonTapped(_ sender: UIButton) {
        let allRatingsViewController = AllRAtingsViewController()
        allRatingsViewController.addCustomBackButton(isLargeNavigation: true)
        allRatingsViewController.spid = dataSource.id
        allRatingsViewController.isFromSPProfile = true
        self.navigationController?.pushViewController(allRatingsViewController, animated: true)
    }
}


/*
extension WorkerProfileViewController : UICollectionViewDelegate , UICollectionViewDataSource , UICollectionViewDelegateFlowLayout {
    
    //MARK: - CollectionViewDelegate and DataSource
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return imagesURL.count > 0 ? imagesURL.count : 0
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell = CarouselCollectionViewCell.cellForCollectionView(collectionView: collectionView, atIndexPath: indexPath)
        
        if let url = URL(string: imagesURL[indexPath.row]) {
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
        }
}
*/
