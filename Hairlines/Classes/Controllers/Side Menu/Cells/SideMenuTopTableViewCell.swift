//
//  SideMenuTopTableViewCell.swift
//  Boon4
//
//  Created by Mac on 20/09/2018.
//  Copyright © 2018 UmairAFzal. All rights reserved.
//

import UIKit
import Cosmos

class SideMenuTopTableViewCell: UITableViewCell {

    @IBOutlet weak var profileImageView: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var ratingView: CosmosView!
    @IBOutlet weak var ratingLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        ratingView.settings.fillMode = .precise
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    class func cellForTableView(tableView: UITableView) -> SideMenuTopTableViewCell {
        let kSideMenuTopTableViewCellIdentifier = "kSideMenuTopTableViewCellIdentifier"
        tableView.register(UINib(nibName: "SideMenuTopTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kSideMenuTopTableViewCellIdentifier)
        let cell = tableView.dequeueReusableCell(withIdentifier: kSideMenuTopTableViewCellIdentifier) as! SideMenuTopTableViewCell
        return cell
    }
}
