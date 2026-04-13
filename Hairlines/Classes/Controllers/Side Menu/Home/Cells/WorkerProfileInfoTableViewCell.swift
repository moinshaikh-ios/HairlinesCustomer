//
//  ProfileInfoableViewCell.swift
//  MobiMover
//
//  Created by Junaid Umer on 2/23/19.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit

class WorkerProfileInfoTableViewCell: UITableViewCell {

    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var descriptionLabel: UILabel!
//    @IBOutlet weak var hourlyRateLabel: UILabel!
    @IBOutlet weak var jobsCountLabel: UILabel!
    @IBOutlet weak var ratingLabel: UILabel!
    @IBOutlet weak var profileImageView: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    
    @IBOutlet var shadowViews: [UIView]!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        
        //for view in shadowViews {
            //view.layer.applyShadow()
        //}
        cardView.layer.masksToBounds = false
        cardView.layer.cornerRadius = 2.0
        cardView.layer.backgroundColor = UIColor.white.cgColor
        cardView.layer.borderColor = UIColor.clear.cgColor
        cardView.layer.borderWidth = 1.0
        cardView.layer.shadowColor = UIColor.black.cgColor
        cardView.layer.shadowOffset = CGSize.zero
        cardView.layer.shadowOpacity = 0.2
        cardView.layer.shadowRadius = 3.0
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    class func instanceFromNib() -> WorkerProfileInfoTableViewCell {
        return UINib(nibName: "WorkerProfileInfoTableViewCell", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! WorkerProfileInfoTableViewCell
    }
    
    class func cellForTableView(tableView: UITableView, atIndexPath indexPath: IndexPath) -> WorkerProfileInfoTableViewCell {
        let kProfileTableViewCellIdentifier = "kProfileInfoTableViewCellIdentifier"
        tableView.register(UINib(nibName: "WorkerProfileInfoTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kProfileTableViewCellIdentifier)
        
        let cell = tableView.dequeueReusableCell(withIdentifier: kProfileTableViewCellIdentifier, for: indexPath) as! WorkerProfileInfoTableViewCell
        
        return cell
    }
}
