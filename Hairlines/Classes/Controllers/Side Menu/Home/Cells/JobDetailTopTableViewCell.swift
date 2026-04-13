//
//  JobDetailTopTableViewCell.swift
//  B4 Driver
//
//  Created by Huzaifa on 9/27/18.
//  Copyright © 2018 MobInspire. All rights reserved.
//

import UIKit
import Cosmos

protocol JobDetailTopTableViewCellDelegate {
    func didTappedCallButton()
    func didTappedMessageButton()
}

class JobDetailTopTableViewCell: UITableViewCell {

    @IBOutlet weak var yourCustomerLabel: UILabel!
    @IBOutlet weak var profileImageView: UIImageView!
    @IBOutlet weak var userNameLabel: UILabel!
    @IBOutlet weak var userRatingView: CosmosView!
    @IBOutlet weak var userRatingLabel: UILabel!
    @IBOutlet weak var messageButton: UIButton!
    @IBOutlet weak var callButton: UIButton!
    @IBOutlet weak var activeButtonsView: UIView!
    @IBOutlet weak var activeButtonsHeight: NSLayoutConstraint!
    @IBOutlet weak var rateButton: UIButton!
    @IBOutlet weak var separatorView: UIView!
    @IBOutlet weak var messageCountLabel: UILabel!
    
    var delegate: JobDetailTopTableViewCellDelegate?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    
    class func instanceFromNib() -> JobDetailTopTableViewCell {
        return UINib(nibName: "JobDetailTopTableViewCell", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! JobDetailTopTableViewCell
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    class func cellForTableView(tableView: UITableView) -> JobDetailTopTableViewCell {
        let kJobDetailTopTableViewCellIdentifier = "kJobDetailTopTableViewCellIdentifier"
        tableView.register(UINib(nibName: "JobDetailTopTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kJobDetailTopTableViewCellIdentifier)
        let cell = tableView.dequeueReusableCell(withIdentifier: kJobDetailTopTableViewCellIdentifier) as! JobDetailTopTableViewCell
        return cell
    }
    
    func configureCell(jobStatus: String) {
    }
    
    @IBAction func messageButtonTapped(_ sender: Any) {
        delegate?.didTappedMessageButton()
    }
    
    @IBAction func callButtonTapped(_ sender: Any) {
        delegate?.didTappedCallButton()
    }
}
