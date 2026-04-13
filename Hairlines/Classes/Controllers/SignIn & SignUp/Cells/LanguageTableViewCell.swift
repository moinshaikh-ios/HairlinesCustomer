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
    @IBOutlet weak var radioImageView: UIImageView!
    @IBOutlet weak var radioButton: UIButton!
    
    @IBOutlet weak var innerView: UIView!
    @IBOutlet weak var forwardImageView: UIImageView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        innerView.layer.masksToBounds = false
        innerView.layer.cornerRadius = 5.0
        innerView.layer.backgroundColor = UIColor.white.cgColor
        innerView.layer.borderColor = UIColor.clear.cgColor
        innerView.layer.borderWidth = 2.0
        innerView.layer.shadowColor = UIColor.black.cgColor
        innerView.layer.shadowOffset = CGSize.zero
        innerView.layer.shadowOpacity = 0.2
        innerView.layer.shadowRadius = 3.0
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
