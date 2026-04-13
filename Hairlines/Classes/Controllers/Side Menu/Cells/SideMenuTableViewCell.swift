//
//  SideMenuTableViewCell.swift
//  Boon4
//
//  Created by Mac on 20/09/2018.
//  Copyright © 2018 UmairAFzal. All rights reserved.
//

import UIKit

class SideMenuTableViewCell: UITableViewCell {

    @IBOutlet weak var notifiationView: UIView!
    @IBOutlet weak var leftImageView: UIImageView!
    @IBOutlet weak var NameLabel: UILabel!
    @IBOutlet weak var badgeLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        
        
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
        
    class func cellForTableView(tableView: UITableView) -> SideMenuTableViewCell {
        let kSideMenuTableViewCellIdentifier = "kSideMenuTableViewCellIdentifier"
        tableView.register(UINib(nibName: "SideMenuTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kSideMenuTableViewCellIdentifier)
        let cell = tableView.dequeueReusableCell(withIdentifier: kSideMenuTableViewCellIdentifier) as! SideMenuTableViewCell
        return cell
    }
}
