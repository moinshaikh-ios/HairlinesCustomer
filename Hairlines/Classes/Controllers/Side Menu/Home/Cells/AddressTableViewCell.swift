//
//  AddressTableViewCell.swift
//  Boon4Screens
//
//  Created by Umair Afzal on 23/09/2018.
//  Copyright © 2018 Umair Afzal. All rights reserved.
//

import UIKit

class AddressTableViewCell: UITableViewCell {

    @IBOutlet weak var iconImageView: UIImageView!
    @IBOutlet weak var addressTitleLabel: UILabel!
    @IBOutlet weak var addressDetailLabel: UILabel!
    @IBOutlet weak var editHomeWorkButton: UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    class func cellForTableView(tableView: UITableView) -> AddressTableViewCell {
        let kAddressTableViewCellIdentifier = "kAddressTableViewCellIdentifier"
        tableView.register(UINib(nibName: "AddressTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kAddressTableViewCellIdentifier)
        let cell = tableView.dequeueReusableCell(withIdentifier: kAddressTableViewCellIdentifier) as! AddressTableViewCell
        return cell
    }
}
