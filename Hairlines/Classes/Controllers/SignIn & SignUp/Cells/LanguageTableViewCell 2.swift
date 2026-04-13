//
//  LanguageTableViewCell.swift
//  TradesMen Worker
//
//  Created by Umer mac on 09/01/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit

class LanguageTableViewCell: UITableViewCell {
    
    //MARK:- Variables & Constants
    @IBOutlet weak var languageNameLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    class func cellForRow(at tableView: UITableView,indexPath: IndexPath) -> LanguageTableViewCell {
        let kLanguageTableViewCellIdentifier = "kLanguageTableViewCellIdentifier"
        tableView.register(UINib(nibName: "LanguageTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kLanguageTableViewCellIdentifier)
        let cell = tableView.dequeueReusableCell(withIdentifier: kLanguageTableViewCellIdentifier, for: indexPath) as! LanguageTableViewCell
        return cell
    }
}
