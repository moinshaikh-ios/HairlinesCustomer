//
//  AddButtonTableViewCell.swift
//  TradesMen Worker
//
//  Created by Umer mac on 16/01/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit

class AddButtonTableViewCell: UITableViewCell {

    //MARKS:- Variables & Constants
    @IBOutlet weak var addLineItemButton: UIButton!
    @IBOutlet weak var lblNote: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    class func instanceFromNib() -> AddButtonTableViewCell {
        return UINib(nibName: "AddButtonTableViewCell", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! AddButtonTableViewCell
    }
    
    class func cellForTableView(at tableView: UITableView,indexPath: IndexPath) -> AddButtonTableViewCell {
        let kAddButtonTableViewCellIdentifier = "kAddButtonTableViewCellIdentifier"
        tableView.register(UINib(nibName: "AddButtonTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kAddButtonTableViewCellIdentifier)
        let cell = tableView.dequeueReusableCell(withIdentifier: kAddButtonTableViewCellIdentifier) as! AddButtonTableViewCell
        return cell
    }
}
