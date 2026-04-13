//
//  PromoCodesViewController.swift
//  My Groser
//
//  Created by Huzaifa on 17/04/2019.
//  Copyright © 2019 MobInspire. All rights reserved.
//

import UIKit
import ObjectMapper

class PromoCodesViewController: UIViewController {

    @IBOutlet weak var tableView: UITableView!
    
    var dataSource = Mapper<PromoCodes>().map(JSONObject: [:])!
    var offset = 0
    var localizable = [String: String]()
    var isFirstLoad = true
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        offset = 0
        dataSource = Mapper<PromoCodes>().map(JSONObject: [:])!
        loadData()
        /*
        //////////
        DispatchQueue.main.async {
            
            CoreDataHelper.fetchLanguage(withKeyPrefix: Localization.LocalizablePromoCode.screen_specifier, completion: { (loc, error) in
                
                if error == nil, let localizable = loc {
                    self.title = localizable[Localization.LocalizablePromoCode.title]
                    self.localizable = localizable
                    self.tableView.reloadData()
                }
            })
        }
        //////////
        */
        
        //Utility.pullToRefresh(implementTo: self, AndAddTo: tableView)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        ///setupLargeNavigationbar(title: "Promo Codes", detail: "", icon: nil)
        setUPNavigationbar(title: "Promo Codes".localized, detail: "", viewController: self)
        
        //let appDelegate = UIApplication.shared.delegate as? AppDelegate
        //appDelegate?.delegate = self
        
        //navigationController?.addCustomBarButton(controller: self, title: "", image: #imageLiteral(resourceName: "AppIcon"), direction: .right)
        
        /*
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            
            UIView.animate(withDuration: 1.0, animations: {
                
                if User.shared.notificationCount > 0 {
                    self.navigationItem.leftBarButtonItem?.addBadge(number: User.shared.notificationCount, withOffset: kNotificationBadgeOffset, andColor: UIColor.green, andFilled: true)//, shouldShowCount: false
                    
                } else {
                    self.navigationItem.leftBarButtonItem?.removeBadge()
                }
            })
        }
        */
      
    }
    
    func loadData(showLoading: Bool = true) {
        
        Utility.showLoading(viewController: self)
        
        dataSource.getPromoCodes(viewController: self, offset: offset, showLoading: showLoading) { (result, error, message) in
            self.isFirstLoad = false
            
            if error == nil {
                //Utility.endRefreshing(tableView: self.tableView)
                Utility.hideLoading(viewController: self)
                
                
                if self.dataSource.promoCodes.count >= kOffSet {
                    self.dataSource.promoCodes.append(contentsOf: result.promoCodes)
                    
                } else {
                    self.dataSource = result
                    
                    if self.dataSource.promoCodes.count > 0 {
                        
                        guard let dbData = Utility.getPromoCode() else {
                            self.tableView.reloadData()
                            return
                        }
                        let promoId = dbData.promCode.id
                        
                        let appliedPromo = self.dataSource.promoCodes.filter({ $0.id == promoId })
                        if appliedPromo.count > 0 {
                            appliedPromo[0].isPromoApplied = true
                        }
                    }
                }
                
                self.tableView.reloadData()
            }
            
            self.tableView.reloadData()
        }
    }
}

extension PromoCodesViewController: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        
        if isFirstLoad {
            return 1
        }
        
        if dataSource.promoCodes.count == 0 {
            //Utility.emptyTableViewMessageWithImage(image: #imageLiteral(resourceName: "no_promo"), message: "No Promo Codes", buttonTitle: "", isButton: false, attributedString: nil, viewController: self, tableView: tableView)
            //Utility.emptyTableViewMessage(withButton: false, image: #imageLiteral(resourceName: "empty_screen"), message: "No Promo Codes", viewController: self, tableView: tableView)
            Utility.emptyTableViewMessage(message: "No Promo Codes", viewController: self, tableView: tableView)
            return 0
        }
        
        tableView.backgroundView = UIView()
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        ///return isFirstLoad ? 2 : dataSource.promoCodes.count
        return dataSource.promoCodes.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.register(PromoCodesTableViewCell.self, indexPath: indexPath)
        
        if !isFirstLoad {
            cell.configureCell(data: dataSource.promoCodes[indexPath.row])
            cell.delegate = self
        }
        cell.localizable = localizable
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let vc = PromoDescriptionPopupViewController()
        vc.dataSource = self.dataSource.promoCodes[indexPath.row]
        vc.modalPresentationStyle = .overCurrentContext
        self.present(vc, animated: true)
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        
        guard let cell = cell as? PromoCodesTableViewCell else {
            return
        }
        
        /*
        //////////
        if isFirstLoad {
            cell.contentView.animateAllSkeletableViews()
        } else {
            cell.contentView.stopAllSkeletonAnimations()
        }
        //////////
        */
    }
    
    // MARK: - UIScrollView Delegate
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        
        if ((tableView.contentOffset.y + tableView.frame.size.height) >= tableView.contentSize.height) {
            
            if dataSource.promoCodes.count < dataSource.totalCount && !isFirstLoad {
                offset += kOffSet
                loadData()
            }
        }
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
}

extension PromoCodesViewController: PromoCodeTableViewCellDelegate, RefreshControlDelegate {
    
    // MARK: - PromoCodeTableViewCellDelegate
    
    func didTappedUseCodeButton(cell: PromoCodesTableViewCell) {
        Utility.clearPromoCode()
        if let indexPath = tableView.indexPath(for: cell) {
            
            /*
             let promo = Mapper<LastPromoCode>().map(JSONObject: [:])!
             
             promo.applyPromoCodes(viewController: self, promocodeId: 0, promoCode: dataSource.promoCodes[indexPath.row].code) { (result, error, message) in
             
             if error == nil {
             _ = self.dataSource.promoCodes.map({$0.isPromoApplied = false})
             self.dataSource.promoCodes[indexPath.row].isPromoApplied = true
             //NSError.showErrorWithMessage(message: message ?? "", viewController: self, type: .success)
             User.shared.selectedPromoCode = self.dataSource.promoCodes[indexPath.row]
             Utility.savePromoCode()
             //promo = result
             //self.tableView.reloadRows(at: [indexPath], with: .none)
             self.tableView.reloadData()
             }
             }*/
            
            _ = self.dataSource.promoCodes.map({$0.isPromoApplied = false})
            self.dataSource.promoCodes[indexPath.row].isPromoApplied = true
            User.shared.selectedPromoCode = self.dataSource.promoCodes[indexPath.row]
            Utility.savePromoCode()
            
            CreateJob.shared().promoCode = dataSource.promoCodes[indexPath.row].code
            
            UserDefaults.standard.set(dataSource.promoCodes[indexPath.row].code, forKey: kPromoCodeApplied)
            
            self.tableView.reloadData()
            
        }
    }
    
    // MARK: - RefreshControlDelegate
    
    func refreshDataButtonTapped() {
        
        if !isFirstLoad {
            offset = 0
            dataSource = Mapper<PromoCodes>().map(JSONObject: [:])!
            loadData(showLoading: false)
        }
    }
    
    // MARK: - ApplicationMainDelegate
    /*
    func reloadData() {
        User.shared.notificationCount = User.shared.notificationCount + 1
        
        if User.shared.notificationCount == 1 {
            self.navigationItem.leftBarButtonItem?.addBadge(number: User.shared.notificationCount, withOffset: kNotificationBadgeOffset, andColor: UIColor.green, andFilled: true)//, shouldShowCount: false
        }
    }*/
}


extension PromoCodesViewController: BarButtonHandler {
    
    func rightBarButton(sender: UIButton) {
        //Utility.setupHomeViewController()
    }
}

