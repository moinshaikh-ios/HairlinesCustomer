//
//  DriverOffersTableViewCell.swift
//  Boon4
//
//  Created by Mac on 21/09/2018.
//  Copyright © 2018 UmairAFzal. All rights reserved.
//

import UIKit
import Cosmos



class JobsTableViewCell: UITableViewCell {

    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var ratingView: CosmosView!
    @IBOutlet weak var ratingLabel: UILabel!

    @IBOutlet weak var priceLabel: UILabel!
    @IBOutlet weak var statusLabel: UILabel!
    @IBOutlet weak var jobNameLabel: UILabel!
    @IBOutlet weak var jobTimeLabel: UILabel!
    @IBOutlet weak var jobAddressLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    
    class func instanceFromNib() -> JobsTableViewCell {
        return UINib(nibName: "JobsTableViewCell", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! JobsTableViewCell
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
    
    class func cellForTableView(at tableView: UITableView,indexPath: IndexPath) -> JobsTableViewCell {
        let kJobsTableViewCellIdentifier = "kJobsTableViewCellIdentifier"
        tableView.register(UINib(nibName: "JobsTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kJobsTableViewCellIdentifier)
        let cell = tableView.dequeueReusableCell(withIdentifier: kJobsTableViewCellIdentifier) as! JobsTableViewCell
        return cell
    }
}
