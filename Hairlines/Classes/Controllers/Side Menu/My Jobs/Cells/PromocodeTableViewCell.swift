//
//  PromocodeTableViewCell.swift
//  asas
//
//  Created by Umair Afzal on 21/09/2018.
//  Copyright © 2018 Umair Afzal. All rights reserved.
//

import UIKit

protocol PromocodeTableViewCellDelegate {
    func didTappedAddPromocodeButton(cell: PromocodeTableViewCell)
    func didTappedApplyButton(cell: PromocodeTableViewCell)
}

class PromocodeTableViewCell: UITableViewCell {

    @IBOutlet weak var addPromocodeButton: UIButton!
    @IBOutlet weak var promocodeTextField: UITextField!
    @IBOutlet weak var applyButton: UIButton!
    
    var delegate: PromocodeTableViewCellDelegate?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    class func cellForTableView(tableView: UITableView, atIndexPath indexPath: IndexPath) -> PromocodeTableViewCell {
        let kPromocodeTableViewCellIdentifier = "kPromocodeTableViewCellIdentifier"
        tableView.register(UINib(nibName: "PromocodeTableViewCell", bundle: nil), forCellReuseIdentifier: kPromocodeTableViewCellIdentifier)
        
        let cell = tableView.dequeueReusableCell(withIdentifier: kPromocodeTableViewCellIdentifier, for: indexPath) as! PromocodeTableViewCell
        
        return cell
    }
    
    @IBAction func addPromocodeButtonTapped(_ sender: Any) {
        delegate?.didTappedAddPromocodeButton(cell: self)
    }
    
    @IBAction func applyButtonTapped(_ sender: Any) {
        delegate?.didTappedApplyButton(cell: self)
    }
}
