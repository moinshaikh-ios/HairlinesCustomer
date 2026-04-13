//
//  CostBreakDownViewController.swift
//  asas
//
//  Created by Umair Afzal on 21/09/2018.
//  Copyright © 2018 Umair Afzal. All rights reserved.
//

import UIKit
import ObjectMapper

enum CostBreakDownViewControllerJobDetailRows: Int, CaseIterable {
    case serviceCharges = 0
    case providedService
    case refferalDiscount
    case discount
    case cancelationCharges
    case gratuity
    case walletAmount
}

enum CostBreakDownViewControllerSummaryRows: Int, CaseIterable {
    case serviceCharges = 0
    case providedService
    case refferalDiscount
    case discount
    case walletAmount
}

enum CostBreakDownViewControllerSections: Int, CaseIterable {
    case charges = 0
    case totalLineItemCosts
    case total
    case addDiscount
}


class CostBreakDownViewController: UIViewController {

    // MARK: - IBOutlets & Variables
    
    @IBOutlet weak var tableView: UITableView!
    var dataSource = Mapper<JobDetail>().map(JSONObject: [:])!
    var estCostBreakDown = Mapper<CostBreakDown>().map(JSONObject: [:])!
    var isFromJobDetail = false
    var serviceHourlyRate: Float = 0.0
    var isPromoShown = false
    var spProfileId = ""
    
    // MARK: - UIViewController Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.tableFooterView = UIView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        let appDelegate = UIApplication.shared.delegate as! AppDelegate
        appDelegate.delegate = self
        self.removeLargeNavigationBar()
        ///setupLargeNavigationbar(title: "Cost Breakdown", detail: "", icon: nil)
        setUPNavigationbar(title: "Cost Breakdown".localized, detail: "", viewController: self)
        if !isFromJobDetail {
            getCostBreakDown(spProfileId: CreateJob.shared().worker.id)
        }
        
    }
    
    
    
    func getCostBreakDown(spProfileId: String) {
        
        
        Utility.showLoading(viewController: self)

        APIClient.shared.getEstimatedCostBreakdown(promocode: UserDefaults.standard.string(forKey: kPromoCodeApplied) ?? "", spProfileId: spProfileId) {(result,error) in
            Utility.hideLoading(viewController: self)

            if error != nil {
                //CreateJob.shared().promoCode = ""
                error?.showErrorBelowNavigation(viewController: self)

            } else {
                
                if let data = Mapper<CostBreakDown>().map(JSONObject: result) {
                    //CreateJob.shared().promoCode = cell.promocodeTextField.text!
                    
                    self.estCostBreakDown = data
                    self.isPromoShown = false
//                    Utility.clearPromoCode()
                    self.tableView.reloadData()
                }
            }
        }
    }
    
}

extension CostBreakDownViewController: UITableViewDataSource, UITableViewDelegate {
    
    // MARK: - UITableView Datasource
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return CostBreakDownViewControllerSections.allCases.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        switch CostBreakDownViewControllerSections(rawValue: section)! {
        case .charges:
            
            if isFromJobDetail {
                 return CostBreakDownViewControllerJobDetailRows.allCases.count
            } else {
                return CostBreakDownViewControllerSummaryRows.allCases.count
            }
        case .totalLineItemCosts:
            
            if self.dataSource.costBreakDown.lineItems.count == 0 {
                return 0
            } else {
                return 1 + self.dataSource.costBreakDown.lineItems.count
            }
        case .total:
            return 1
        case .addDiscount:
            return isFromJobDetail ? 0 : 1
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = CostBreakDownTableViewCell.cellForTableView(tableView: tableView, atIndexPath: indexPath)
        
        // Due some Error while Scrolling
//        cell.leftLabel.text = ""
//        cell.rightLabel.text = ""
        
        cell.leftLabel.textColor = UIColor.descriptionTextLight()
        cell.rightLabel.textColor = .black
        
        switch CostBreakDownViewControllerSections(rawValue: indexPath.section)! {
        case .charges:
            if isFromJobDetail {
                switch CostBreakDownViewControllerJobDetailRows(rawValue:indexPath.row)! {
                    
                case .serviceCharges:
                    cell.leftLabel.text = "Tax".localized//"Service Charges".localized
                    cell.rightLabel.text = dataSource.spJobStatus != 9 ? dataSource.costBreakDown.serviceCharges.stringFormate() : "$0.0"
                    
                case .providedService:
                    cell.leftLabel.text = "\(CreateJob.shared().subServiceName) Charges"
                    cell.rightLabel.text = dataSource.spJobStatus != 9 ? dataSource.costBreakDown.totalJobAmount.stringFormate() : "$0.0"
                    
                case .gratuity:
                    
                    if dataSource.costBreakDown.gratuity == 0.0 {
                        return UITableViewCell()
                    }
                    
                    cell.leftLabel.text = "Tip".localized
                    cell.rightLabel.text = "\(dataSource.costBreakDown.currency) \(dataSource.costBreakDown.gratuity)"
                case .cancelationCharges:
                    
                    if dataSource.costBreakDown.cenclationCharges == 0.0 {
                        return UITableViewCell()
                    }
                    
                    cell.leftLabel.text = "Cancellation Charges".localized
                    cell.rightLabel.text = "\(dataSource.costBreakDown.currency) \(dataSource.costBreakDown.cenclationCharges)"
                case .discount:

                    if dataSource.costBreakDown.discountAmount == 0.0 {
                        return UITableViewCell()
                    }
                    
                    cell.leftLabel.text = "Promocode Discount".localized
                    cell.rightLabel.text = dataSource.spJobStatus != 9 ? "-\(dataSource.costBreakDown.currency) \(dataSource.costBreakDown.discountAmount)" : "0.0"
                case .refferalDiscount:
                    
                    if dataSource.costBreakDown.referralDiscount == 0.0  {
                        return UITableViewCell()
                    }
                    
                    cell.leftLabel.text = "Referral Discount".localized
                    cell.rightLabel.text = dataSource.spJobStatus != 9 ? dataSource.costBreakDown.referralDiscount.stringFormate(withCurrency: true) : "0.0"
                case .walletAmount:
                    //if dataSource.costBreakDown.walletAmount == 0.0  {
                    //    return UITableViewCell()
                    //}
                    cell.leftLabel.text = "Wallet Amount".localized
                    cell.rightLabel.text = dataSource.spJobStatus != 9 ? dataSource.costBreakDown.walletAmount.stringFormate(withCurrency: true) : "0.0"
                }
            } else {
                
                switch CostBreakDownViewControllerSummaryRows(rawValue:indexPath.row)! {
                case .serviceCharges:
                    cell.leftLabel.text = "Tax".localized//"Service Charges".localized
                    cell.rightLabel.text = estCostBreakDown.serviceCharges.stringFormate()
                case .providedService:
                    cell.leftLabel.text = "\(CreateJob.shared().subServiceName) Charges"
                    cell.rightLabel.text = estCostBreakDown.totalJobAmount.stringFormate()
                case .discount:
                    cell.leftLabel.text = "Promocode Discount".localized
                    cell.rightLabel.text = estCostBreakDown.discountAmount.stringFormateMinus()
                case .refferalDiscount:
                    cell.leftLabel.text = "Referral Discount".localized
                    cell.rightLabel.text = estCostBreakDown.referralDiscount.stringFormate()
                case .walletAmount:
                    
                    //if dataSource.costBreakDown.walletAmount == 0.0  {
                    //    return UITableViewCell()
                    //}
                    cell.leftLabel.text = "Wallet Amount".localized
                    cell.rightLabel.text = estCostBreakDown.walletAmount.stringFormate()
                    
                }
            }

        case .totalLineItemCosts:
            
            if indexPath.row == 0 {
                if dataSource.costBreakDown.lineItems.count > 0 {
                    cell.leftLabel.text = "Line items cost".localized
                    cell.rightLabel.text = "\(dataSource.costBreakDown.currency) \(dataSource.costBreakDown.totalLineItemAmount)"
                } else {
                    return UITableViewCell()
                }
            } else {
                let lineItem =  dataSource.costBreakDown.lineItems[indexPath.row - 1]
                
                cell.leftLabel.text = "\(lineItem.itemName) x\(lineItem.itemQuantity)"
                cell.rightLabel.text = "\(dataSource.costBreakDown.currency) \(lineItem.itemPrice)"
            }
        case .total:
            let topCell = DeliveryCostTableViewCell.cellForTableView(at: tableView, indexPath: indexPath)
            topCell.deliveryCostLabel.text = "Total Charges".localized
            
            if isFromJobDetail {
                topCell.ammountLabel.text = "\(dataSource.costBreakDown.currency) \(dataSource.costBreakDown.totalAmount)"
            } else {
                topCell.ammountLabel.text = "\(estCostBreakDown.currency) \(estCostBreakDown.totalAmount)"
            }
            
            topCell.deliveryCostLabel.textColor = .black
            
            topCell.deliveryCostLabel.font = UIFont.appThemeMediumFontWithSize(16)
            
            topCell.rightArrow.isHidden = true
            topCell.bottomLine.isHidden = isFromJobDetail
            return topCell
            
        case .addDiscount:
            let promoCell = PromocodeTableViewCell.cellForTableView(tableView: tableView, atIndexPath: indexPath)
            promoCell.addPromocodeButton.setTitle("Add Promocode".localized, for: .normal)
            promoCell.addPromocodeButton.isUserInteractionEnabled = true
            promoCell.applyButton.setTitle("APPLY".localized, for: .normal)
            promoCell.promocodeTextField.placeholder = "Enter Promocode".localized
            promoCell.delegate = self
            
            promoCell.addPromocodeButton.isHidden = isPromoShown
            promoCell.promocodeTextField.isHidden = !isPromoShown
            promoCell.applyButton.isHidden = !isPromoShown
            
            return promoCell
        }
       
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        
        switch CostBreakDownViewControllerSections(rawValue: indexPath.section)! {
        case .charges:
            if isFromJobDetail {
                if  (indexPath.row == CostBreakDownViewControllerJobDetailRows.discount.rawValue && dataSource.costBreakDown.discountAmount == 0.0)
                    || (indexPath.row == CostBreakDownViewControllerJobDetailRows.refferalDiscount.rawValue && dataSource.costBreakDown.referralDiscount == 0.0)
                    || (indexPath.row == CostBreakDownViewControllerJobDetailRows.cancelationCharges.rawValue && dataSource.costBreakDown.cenclationCharges == 0.0)
                    || (indexPath.row == CostBreakDownViewControllerJobDetailRows.gratuity.rawValue && dataSource.costBreakDown.gratuity == 0.0) {
                    return 0
                }
            }
        case .totalLineItemCosts, .total:
            break
        case .addDiscount:
             return 70
            
        }
        
        return UITableView.automaticDimension
    }
}

extension CostBreakDownViewController: PromocodeTableViewCellDelegate {

    func didTappedAddPromocodeButton(cell: PromocodeTableViewCell) {
        isPromoShown = true
        tableView.reloadData()
    }

    func didTappedApplyButton(cell: PromocodeTableViewCell) {
        guard let promoText = cell.promocodeTextField.text, !promoText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            NSError.showErrorWithMessage(message: "Please enter discount code".localized, viewController: self)
            return
        }
        
        guard let verifyPromocode = cell.promocodeTextField.text, verifyPromocode.trimmingCharacters(in: .whitespacesAndNewlines) != UserDefaults.standard.string(forKey: kGetLocationIfNotSet) else {
            NSError.showErrorWithMessage(message: "This promocode is already applied".localized, viewController: self)
            return
        }
        
        Utility.showLoading(viewController: self)

        APIClient.shared.getEstimatedCostBreakdown(promocode: cell.promocodeTextField.text!, spProfileId: CreateJob.shared().worker.id) {(result,error) in
            Utility.hideLoading(viewController: self)

            if error != nil {
                //CreateJob.shared().promoCode = ""
                error?.showErrorBelowNavigation(viewController: self)

            } else {
                
                if let data = Mapper<CostBreakDown>().map(JSONObject: result) {
                    
                    CreateJob.shared().promoCode = cell.promocodeTextField.text!
                    
                    UserDefaults.standard.set(cell.promocodeTextField.text!, forKey: kPromoCodeApplied)
                    
                    
                    cell.promocodeTextField.text = ""
                    NSError.showErrorWithMessage(message: "Promocode applied successfully", viewController: self, type: .success)
                    
                    self.estCostBreakDown = data
                    self.isPromoShown = false
                    self.tableView.reloadData()
                }
            }
        }
    }
}

extension CostBreakDownViewController: ApplicationMainDelegate {
    func didBecomeActive() {
        
    }
    
    func didReceiveNewMessageEvent(message: Message) {
        
    }
    
    func didRecieveSpOfferAcceptedEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpOfferRejectedEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecievejobTimeOutEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpOnWayEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpArrivedEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpStartJobEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpCompleteJobEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpCancelJobEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpResumeJobEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpPauseJobEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpLocationTrackingEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpAddLineItemEvent(data: UserPushNotitfication) {
        getCostBreakDown(spProfileId: spProfileId)
    }
    
    func didRecieveSpConsultServiceEvent(data: UserPushNotitfication) {
        getCostBreakDown(spProfileId: spProfileId)
    }
    
    func didRecieveSpDeleteLineItemEvent(data: UserPushNotitfication) {
        
    }
    func didRecieveSpUpdateLineItemEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveAdminCompleteJobEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveNotificationFromAdminEvent(data: UserPushNotitfication) {
        
    }
    
        
}
