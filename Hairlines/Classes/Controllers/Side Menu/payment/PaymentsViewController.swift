//
//  PaymentsViewController.swift
//  Labour Choice
//
//  Created by Umair on 11/07/2017.
//  Copyright © 2017 talha. All rights reserved.
//

import UIKit
import ObjectMapper
//import PassKit
//import Stripe

class PaymentsViewController: UIViewController, UITableViewDelegate, UITableViewDataSource, PaymentCardTableViewCellDelegate, AddCreditCardDelegate, BarButtonHandler {
    

    // MARK: - Variables & Constants

    @IBOutlet weak var tableView: UITableView!

    var cards = [CreditCards]()
    var dataSource = Mapper<StripeCustomer>().map(JSON: [:])!
    var refreshControl = UIRefreshControl()
    var isFirstLoad = true

    let addButtonCell = AddButtonTableViewCell.instanceFromNib()
    
    // MARK: - UIViewController Methods

    override func viewDidLoad() {
        super.viewDidLoad()

        setupViewControllerUI()
        setupNavigationBarUI()
        loadData()
        
        // Do any additional setup after loading the view.
    }

    override func viewWillAppear(_ animated: Bool) {
        ///setupLargeNavigationbar(title: "Payment", detail: "", icon: nil, imageUrl: nil, rightSpace: 50)
        setUPNavigationbar(title: "Payment".localized, detail: "", viewController: self)
    }

    // MARJ: - UIVIewContorller Methods

    func setupViewControllerUI() {
        tableView.estimatedRowHeight = 44.0
        tableView.rowHeight = UITableView.automaticDimension
        tableView.separatorStyle = .none
        tableView.tableFooterView = UIView()

        refreshControl.addTarget(self, action: #selector(self.handleRefresh(_:)), for: UIControl.Event.valueChanged)
        tableView.addSubview(refreshControl)
        
        addButtonCell.addLineItemButton.addTarget(self, action: #selector(self.rightBarButton(sender:)), for: .touchUpInside)
        addButtonCell.addLineItemButton.setTitle("Add New Payment Method", for: .normal)
    }

    func setupNavigationBarUI() {
       // self.navigationController?.addCustomBarButton(controller: self, image: #imageLiteral(resourceName: "icon_add_location"), isLargeNavigation: false)
    }
    
    // MARK: - Selector
    
    func rightBarButton(sender: UIButton) {
        let addCreditCardViewController = AddCreditCardViewController()
        addCreditCardViewController.delegate = self
        addCreditCardViewController.addCustomBackButton(isLargeNavigation: true)
        self.navigationController?.pushViewController(addCreditCardViewController, animated: true)
    }

    // MARK: - UITableView Data Source

    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        if section == 0 {
            if cards.count == 0 && !isFirstLoad {
                Utility.emptyTableViewMessageWithImage(image: #imageLiteral(resourceName: "no_payment_method"), message: "No payment details found.", viewController: self, tableView: tableView)
                return 0
            }
            
            tableView.backgroundView = UIView()
            return cards.count
            
        } else {
            return 1
        }
        
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
       
        if indexPath.section == 0 {
            let cell = PaymentCardTableViewCell.cellForTableView(tableView: tableView, atIndexPath: indexPath)
            cell.delegate = self
            
            let card = cards[indexPath.row]
            
            cell.cardNoLabel.text = "**** **** **** \(card.lastFour)"
            cell.cardTypeLabel.text = card.brandNameToShow
            
            if card.isDefaultCard == true { // default card
                cell.okButton.setImage(#imageLiteral(resourceName: "checkbox_checked"), for: .normal)
            } else {
                cell.okButton.setImage(#imageLiteral(resourceName: "unfilled_radio"), for: .normal)
            }
            
            cell.cardTypeImageView.image = card.image
            
            return cell
        } else {
             return addButtonCell
        }
      
    }
    
    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        if indexPath.section == 0 {
            let card = cards[indexPath.row]
            return !card.isDefaultCard
        } else {
             return false
        }
    }
    
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
       
        if (editingStyle == .delete) {
            deleteCard(selectedRow: indexPath.row)
        }
    }
    

    // MARK: - PaymentCardTableViewCell Delegate

    func didTapOkButton(cell: PaymentCardTableViewCell) {
        guard let selectedIndexPath = self.tableView.indexPath(for: cell) else { return }
        changeDefaultCard(selectedRow: selectedIndexPath.row)
    }


    // MARK: - AddCreditCardDelegate

    func didFinishAddingCard() {
        loadData()
    }

    // MARK: - Pull to refresh

    @objc func handleRefresh(_ refreshControl: UIRefreshControl) {
        loadData(shouldShowLoader: false)
    }

    // MARK: - Private Methods

    func loadData(shouldShowLoader: Bool = true) {

        dataSource.getStripeCustomer(viewController: self) { [weak self] (result, error) in
            guard let self = self else { return }
            self.refreshControl.endRefreshing()
            
            if error == nil {
                self.isFirstLoad = false
                self.cards = result.cards
                if self.cards.count >= 3
                {
                    self.addButtonCell.isUserInteractionEnabled = false
                    self.addButtonCell.lblNote.isHidden = false
                }
                else
                {
                    self.addButtonCell.isUserInteractionEnabled = true
                    self.addButtonCell.lblNote.isHidden = true
                }
                self.tableView.reloadData()
            }
        }
    }

    func deleteCard(selectedRow: Int) {
        let cardId = self.cards[selectedRow].cardId
        dataSource.deleteCard(cardId: cardId, viewController: self) { (result, error) in
            
            if error == nil {
                self.cards.remove(at: selectedRow)
                if self.cards.count >= 3
                {
                    self.addButtonCell.isUserInteractionEnabled = false
                    self.addButtonCell.lblNote.isHidden = false
                }
                else
                {
                    self.addButtonCell.isUserInteractionEnabled = true
                    self.addButtonCell.lblNote.isHidden = true
                }
                self.tableView.reloadData()
                NSError.showErrorWithMessage(message: "Card deleted successfully", viewController: self, type: .success)
            }
        }
    }
    
    func changeDefaultCard(selectedRow: Int) {
        let cardId = self.cards[selectedRow].cardId
        dataSource.changeDefaulrCard(cardId: cardId, viewController: self) { (result, error) in
            
            if error == nil {
                _ = self.cards.map({$0.isDefaultCard = false})
                self.cards[selectedRow].isDefaultCard = true
                if self.cards.count >= 3
                {
                    self.addButtonCell.isUserInteractionEnabled = false
                    self.addButtonCell.lblNote.isHidden = false
                }
                else
                {
                    self.addButtonCell.isUserInteractionEnabled = true
                    self.addButtonCell.lblNote.isHidden = true
                }
                self.tableView.reloadData()
            }
        }
    }
}
