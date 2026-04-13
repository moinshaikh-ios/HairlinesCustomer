//
//  ProductSectionHeaderTableViewCell.swift
//  Runnahs
//
//  Created by Zeeshan@MobInspire on 14/05/2018.
//  Copyright © 2018 MobInspire. All rights reserved.
//

import UIKit

class EmptyRatingTableViewCell: UITableViewCell {

    // MARK : - Variables And Constants
    
    @IBOutlet weak var sectionTitleLable: UILabel!
    
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    
    
    class func sectionHeaderCellForTableView(tableView: UITableView) -> EmptyRatingTableViewCell {
        let kEmptyRatingTableViewCellIdentifier = "kEmptyRatingTableViewCellIdentifier"
        tableView.register(UINib(nibName: "EmptyRatingTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kEmptyRatingTableViewCellIdentifier)
        let cell = tableView.dequeueReusableCell(withIdentifier: kEmptyRatingTableViewCellIdentifier) as! EmptyRatingTableViewCell
        cell.selectionStyle = .none
        cell.backgroundColor = .clear
        return cell
    }
}
