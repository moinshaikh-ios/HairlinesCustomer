//
//  ProductSectionHeaderTableViewCell.swift
//  Runnahs
//
//  Created by Zeeshan@MobInspire on 14/05/2018.
//  Copyright © 2018 MobInspire. All rights reserved.
//

import UIKit

protocol ProductSectionHeaderTableViewCellDelegate {
    func viewAllButtonTapped(_ sender: UIButton)
}

class ProductSectionHeaderTableViewCell: UITableViewCell {

    // MARK : - Variables And Constants
    
    @IBOutlet weak var sectionTitleLable: UILabel!
    @IBOutlet weak var viewAllButton: UIButton!
    var delegate : ProductSectionHeaderTableViewCellDelegate?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    @IBAction func viewAllButtonTapped(_ sender: UIButton) {
        delegate?.viewAllButtonTapped(sender)
    }
    
    class func sectionHeaderCellForTableView(tableView: UITableView) -> ProductSectionHeaderTableViewCell {
        let kProductSectionHeaderTableViewCellIdentifier = "kProductSectionHeaderTableViewCellIdentifier"
        tableView.register(UINib(nibName: "ProductSectionHeaderTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kProductSectionHeaderTableViewCellIdentifier)
        let cell = tableView.dequeueReusableCell(withIdentifier: kProductSectionHeaderTableViewCellIdentifier) as! ProductSectionHeaderTableViewCell
        cell.selectionStyle = .none
        cell.backgroundColor = .clear
        return cell
    }
}
