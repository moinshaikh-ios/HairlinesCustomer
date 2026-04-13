//
//  AddImageTableViewCell.swift
//  GetTighenUp
//
//  Created by Razi Tiwana on 14/12/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit

class AddImageTableViewCell: UITableViewCell {

    //MARKS:- Variables & Constants
    @IBOutlet weak var addImageButton: UIButton!
    @IBOutlet weak var addedImageView: UIImageView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
    
    class func instanceFromNib() -> AddImageTableViewCell {
        return UINib(nibName: "AddImageTableViewCell", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! AddImageTableViewCell
    }
    
    class func cellForTableView(at tableView: UITableView,indexPath: IndexPath) -> AddImageTableViewCell {
        let kAddImageTableViewCellIdentifier = "kAddImageTableViewCellIdentifier"
       
        tableView.register(UINib(nibName: "AddImageTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kAddImageTableViewCellIdentifier)
       
        let cell = tableView.dequeueReusableCell(withIdentifier: kAddImageTableViewCellIdentifier) as! AddImageTableViewCell
        return cell
    }
    
}
