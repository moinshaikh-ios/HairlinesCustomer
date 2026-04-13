//
//  CardSelectionTableViewCell.swift
//  GetTighenUp
//
//  Created by Zeshan on 23/04/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit

protocol CardSelectionTableViewCellDelegate {
    func addCardButtonTapped(_ sender: UIButton?)
}

class CardSelectionTableViewCell: UITableViewCell {

    @IBOutlet weak var addCardButton: UIButton!
    
    var delegate: CardSelectionTableViewCellDelegate?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    class func cellForTableView(at tableView: UITableView,indexPath: IndexPath) -> CardSelectionTableViewCell {
        let kCardSelectionTableViewCellIdentifier = "kCardSelectionTableViewCellIdentifier"
        tableView.register(UINib(nibName: "CardSelectionTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kCardSelectionTableViewCellIdentifier)
        let cell = tableView.dequeueReusableCell(withIdentifier: kCardSelectionTableViewCellIdentifier) as! CardSelectionTableViewCell
        return cell
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        addCardButton.layer.applyShadow()
    }
    
    @IBAction func addCardButtonTapped(_ sender: UIButton) {
        delegate?.addCardButtonTapped(sender)
    }
}
