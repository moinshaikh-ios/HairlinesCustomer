//
//  SideMenuGuestButtonTableViewCell.swift
//  GetTighenUp
//
//  Created by Razi Tiwana on 16/12/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit

class SideMenuGuestButtonTableViewCell: UITableViewCell {

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    class func cellForTableView(tableView: UITableView) -> SideMenuGuestButtonTableViewCell {
        let kSideMenuGuestButtonTableViewCellIdentifier = "kSideMenuGuestButtonTableViewCellIdentifier"
        tableView.register(UINib(nibName: "SideMenuGuestButtonTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kSideMenuGuestButtonTableViewCellIdentifier)
        let cell = tableView.dequeueReusableCell(withIdentifier: kSideMenuGuestButtonTableViewCellIdentifier) as! SideMenuGuestButtonTableViewCell
        return cell
    }
    
}
