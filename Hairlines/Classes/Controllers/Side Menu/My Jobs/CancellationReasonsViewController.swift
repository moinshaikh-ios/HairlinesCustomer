//
//  CancellationReasonsViewController.swift
//  asas
//
//  Created by Umair Afzal on 21/09/2018.
//  Copyright © 2018 Umair Afzal. All rights reserved.
//

import UIKit
import ObjectMapper
import IQKeyboardManagerSwift

protocol CancellationReasonsViewControllerDelegate {
    func didTappedCancell()
}

class CancellationReasonsViewController: UIViewController {

    // MARK: - IBOutlets & Variables
    
    @IBOutlet weak var cancellationChargesLabel: UILabel!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var detailLabel: UILabel!
    @IBOutlet weak var otherTextView: VTUITextView!
    
    
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var backGroundView: UIView!
    @IBOutlet weak var backgroundViewBottomConstraint: NSLayoutConstraint!
    
    @IBOutlet weak var submitButton: TradesMenButton!
    
    var dataSource = Mapper<Reasons>().map(JSONObject: [:])!
    var delegate: CancellationReasonsViewControllerDelegate?
    var jobId = ""
    var isFirstLoad = true
    var orignalFrame: CGRect?
    
    var language = [String:String]()
    
    // MARK: - UIViewController Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setUpUIViewController()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        IQKeyboardManager.shared.isEnabled = false
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        IQKeyboardManager.shared.isEnabled = true
    }
    
    func setUpUIViewController() {
        titleLabel.text = "Cancellation Reason".localized
        detailLabel.text = "Select your cancellation reason.".localized
        submitButton.setTitle("Submit".localized, for: .normal)
        
        self.dismissOnTap()
        otherTextView.placeholder = "Any other reason".localized
        loadData()
        
        let toolBar = UIToolbar()
        toolBar.barStyle = UIBarStyle.default
        toolBar.isTranslucent = true
        toolBar.sizeToFit()
        
        let doneButton = UIBarButtonItem(title: "Done".localized, style: UIBarButtonItem.Style.plain, target: self, action: #selector(self.doneButtonTapped))
        let spaceButton = UIBarButtonItem(barButtonSystemItem: UIBarButtonItem.SystemItem.flexibleSpace, target: nil, action: nil)
        let cancelButton = UIBarButtonItem(title:  "Cancel".localized, style: UIBarButtonItem.Style.plain, target: self, action: #selector(self.toolBarCancelButtonTapped))
        
        toolBar.setItems([cancelButton, spaceButton, doneButton], animated: false)
        toolBar.tintColor = #colorLiteral(red: 0, green: 0, blue: 0, alpha: 1)
        toolBar.isUserInteractionEnabled = true
        otherTextView.inputAccessoryView = toolBar
        
        
        cancellationChargesLabel.isHidden = true
        
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        orignalFrame = self.view.frame
        backGroundView.roundCorners(uiViewCorners: .top,radius: 2.0)
    }
    
    func loadData() {
        
        dataSource.loadData(packageId: jobId, viewController: self) { (result, error) in
            
            if error == nil {
                self.isFirstLoad = false
                self.dataSource.reasons = result.reasons
                let tt = Mapper<Reason>().map(JSON: [:])!
                tt.reason = "Others".localized
                self.dataSource.reasons.append(tt)
                self.tableView.reloadData()
            }
        }
    }
    
    // MARK: - IBActions
    
    @IBAction func submitButtonTapped(_ sender: Any) {
        
        let id = dataSource.reasons.filter({$0.isSelected == true}).first?.id ?? "nothing"
        
        if id == "" && otherTextView.text == "" {
            NSError.showErrorWithMessage(message: "Please select reason".localized, viewController: self)
            return
            
        } else if id == "nothing" {
            NSError.showErrorWithMessage(message: "Please select reason".localized, viewController: self)
            return
        }
        
        dataSource.cancelPackage(packageId: jobId, reasonId: id, other: otherTextView.text!, viewController: self) { (result, error) in
            
            if error == nil {
                self.dismiss(animated: true, completion: nil)
                self.delegate?.didTappedCancell()
            }
        }
    }
    
    func animateKeyBoard() {
        
        UIView.animate(withDuration: 0.5) {
            self.backgroundViewBottomConstraint.constant = -250
            self.view.layoutIfNeeded()
        }
    }
    
    func animateToDefaultPosition() {
        self.view.layoutIfNeeded()
        
        UIView.animate(withDuration: 0.1) {
            self.backgroundViewBottomConstraint.constant = 0
            self.view.layoutIfNeeded()
        }
    }
    
    // MARK: - Selectors
    
    @objc func doneButtonTapped() {
        
        if otherTextView.isFirstResponder {
            otherTextView.resignFirstResponder()
            
        } else {
            otherTextView.resignFirstResponder()
        }
        
        self.view.frame = orignalFrame!
    }
    
    @objc func toolBarCancelButtonTapped() {
        
        if otherTextView.isFirstResponder {
            otherTextView.resignFirstResponder()
            
        } else {
            otherTextView.resignFirstResponder()
        }
        
        self.view.frame = orignalFrame!
    }
    
}

extension CancellationReasonsViewController: UITableViewDataSource, UITableViewDelegate {
    
    // MARK: - UITableView Datasource
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return isFirstLoad ? 0 : 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return dataSource.reasons.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = CostBreakDownTableViewCell.cellForTableView(tableView: tableView, atIndexPath: indexPath)
        
        let reason = dataSource.reasons[indexPath.row]
            
        cell.leftLabel.textColor = #colorLiteral(red: 0.6274509804, green: 0.6274509804, blue: 0.631372549, alpha: 1)
        cell.rightLabel.textColor = #colorLiteral(red: 0.09019607843, green: 0.08235294118, blue: 0.09019607843, alpha: 1)
        cell.leftLabel.text = reason.reason
        cell.rightLabel.text = ""
        
        if reason.isSelected {
            cell.tickImageView.isHidden = false
            cell.tickImageView.image = #imageLiteral(resourceName: "tick")
            cell.leftLabel.textColor = #colorLiteral(red: 0.09019607843, green: 0.08235294118, blue: 0.09019607843, alpha: 1)
            
            if reason.id == "" {
                otherTextView.isUserInteractionEnabled = true
                
            } else {
                otherTextView.isUserInteractionEnabled = false
            }
            
        } else {
            cell.tickImageView.isHidden = true
            cell.leftLabel.textColor = #colorLiteral(red: 0.6274509804, green: 0.6274509804, blue: 0.631372549, alpha: 1)
        }
        
        return cell
        
        
    }
    
    // MARK: - UITableView Delegate
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        _ = dataSource.reasons.map({$0.isSelected = false})
        dataSource.reasons[indexPath.row].isSelected = true
        tableView.reloadData()
        
        if dataSource.reasons[indexPath.row].id == "" {
            otherTextView.becomeFirstResponder()
            
        } else {
            otherTextView.text = ""
            otherTextView.resignFirstResponder()
        }
        
    }
}

extension CancellationReasonsViewController: UITextViewDelegate {
    
    func textViewDidBeginEditing(_ textView: UITextView) {
        dataSource.reasons.last?.isSelected = true
        tableView.reloadData()
        animateKeyBoard()
    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
        animateToDefaultPosition()
    }
}
