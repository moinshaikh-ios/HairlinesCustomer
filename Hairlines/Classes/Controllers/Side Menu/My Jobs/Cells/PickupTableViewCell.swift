//
//  PickupTableViewCell.swift
//  B4 Driver
//
//  Created by Huzaifa on 9/27/18.
//  Copyright © 2018 MobInspire. All rights reserved.
//

import UIKit

class PickupTableViewCell: UITableViewCell {

    @IBOutlet weak var dotsView: UIView!
    @IBOutlet weak var addressTitleLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    class func cellForTableView(tableView: UITableView) -> PickupTableViewCell {
        let kPickupTableViewCellIdentifier = "kPickupTableViewCellIdentifier"
        tableView.register(UINib(nibName: "PickupTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kPickupTableViewCellIdentifier)
        let cell = tableView.dequeueReusableCell(withIdentifier: kPickupTableViewCellIdentifier) as! PickupTableViewCell
        return cell
    }
    
}
