//
//  JobDetailsTableViewCell.swift
//  TradesMen Worker
//
//  Created by Umer mac on 16/01/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit


class JobDetailsTableViewCell: UITableViewCell {

    //MARK:- Variables & Constant
    @IBOutlet weak var serviceImageView: UIImageView!
    
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var headingLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    
    @IBOutlet weak var editButton: UIButton!
    @IBOutlet weak var viewJobDescriptionButton: UIButton!
    @IBOutlet weak var viewDescriptionButtonHeight: NSLayoutConstraint!
    
    //MARK:- Variables & Constant
    @IBOutlet weak var referenceImageView: UIImageView!
    @IBOutlet weak var referenceView: UIView!
    @IBOutlet weak var referenceViewHeightConstraint: NSLayoutConstraint!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        referenceView.isHidden = true
        referenceViewHeightConstraint.constant = 0
    }
    
    class func instanceFromNib() -> JobDetailsTableViewCell {
        return UINib(nibName: "JobDetailsTableViewCell", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! JobDetailsTableViewCell
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    class func cellForTableView(at tableView: UITableView,indexPath: IndexPath) -> JobDetailsTableViewCell {
        let kJobDetailsTableViewCellIdentifier = "kJobDetailsTableViewCellIdentifier"
        tableView.register(UINib(nibName: "JobDetailsTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kJobDetailsTableViewCellIdentifier)
        let cell = tableView.dequeueReusableCell(withIdentifier: kJobDetailsTableViewCellIdentifier) as! JobDetailsTableViewCell
        return cell
    }
    
}
