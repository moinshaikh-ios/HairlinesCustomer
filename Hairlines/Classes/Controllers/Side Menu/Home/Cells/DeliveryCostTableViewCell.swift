//
//  DeliveryCostTableViewCell.swift
//  Boon4
//
//  Created by Mac on 02/10/2018.
//  Copyright © 2018 UmairAFzal. All rights reserved.
//

import UIKit

class DeliveryCostTableViewCell: UITableViewCell {
    
    @IBOutlet weak var rightArrow: UIImageView!
    @IBOutlet weak var deliveryCostLabel: UILabel!
    @IBOutlet weak var ammountLabel: UILabel!
    @IBOutlet weak var bottomLine: UILabel!
//    @IBOutlet weak var arrawImageWidth: NSLayoutConstraint!
    @IBOutlet weak var arrowTrailing: NSLayoutConstraint!
    @IBOutlet weak var bottomLineLeading: NSLayoutConstraint!
    @IBOutlet weak var imageViewStack: UIStackView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    
    class func instanceFromNib() -> DeliveryCostTableViewCell {
        return UINib(nibName: "DeliveryCostTableViewCell", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! DeliveryCostTableViewCell
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    
    class func cellForTableView(at tableView: UITableView,indexPath: IndexPath) -> DeliveryCostTableViewCell {
        let kDeliveryCostTableViewCellIdentifier = "kDeliveryCostTableViewCellIdentifier"
        tableView.register(UINib(nibName: "DeliveryCostTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kDeliveryCostTableViewCellIdentifier)
        let cell = tableView.dequeueReusableCell(withIdentifier: kDeliveryCostTableViewCellIdentifier) as! DeliveryCostTableViewCell
        return cell
    }
}
