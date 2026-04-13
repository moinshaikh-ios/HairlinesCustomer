//
//  CostBreakDownTableViewCell.swift
//  asas
//
//  Created by Umair Afzal on 21/09/2018.
//  Copyright © 2018 Umair Afzal. All rights reserved.
//

import UIKit

class CostBreakDownTableViewCell: UITableViewCell {

    @IBOutlet weak var leftLabel: UILabel!
    @IBOutlet weak var rightLabel: UILabel!
    @IBOutlet weak var tickImageView: UIImageView!
    @IBOutlet weak var bottomLine: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    class func cellForTableView(tableView: UITableView, atIndexPath indexPath: IndexPath) -> CostBreakDownTableViewCell {
        let kCostBreakDownTableViewCellIdentifier = "kCostBreakDownTableViewCellIdentifier"
        tableView.register(UINib(nibName: "CostBreakDownTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kCostBreakDownTableViewCellIdentifier)
        
        
        let cell = tableView.dequeueReusableCell(withIdentifier: kCostBreakDownTableViewCellIdentifier) as! CostBreakDownTableViewCell
        
        return cell
    }
}
