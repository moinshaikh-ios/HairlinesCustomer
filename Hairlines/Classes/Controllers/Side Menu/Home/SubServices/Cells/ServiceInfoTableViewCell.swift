//
//  ServiceInfoTableViewCell.swift
//  GetTighenUp
//
//  Created by Nemoo on 01/04/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit

class ServiceInfoTableViewCell: UITableViewCell {
    
    @IBOutlet weak var infoLabel : UILabel!
    @IBOutlet weak var durationLabel : UILabel!
    @IBOutlet weak var checkmarkImageView : UIImageView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    class func cellForTableView(at tableView: UITableView,indexPath: IndexPath) -> ServiceInfoTableViewCell {
        let kLineItemTableViewCellIdentifier = "ServiceInfoTableViewCell"
        tableView.register(UINib(nibName: "ServiceInfoTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kLineItemTableViewCellIdentifier)
        let cell = tableView.dequeueReusableCell(withIdentifier: kLineItemTableViewCellIdentifier, for: indexPath) as! ServiceInfoTableViewCell
        cell.selectionStyle = .none
        return cell
    }
    
}
