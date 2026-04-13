//
//  ProfileTableViewCell.swift
//  TradesMen Worker
//
//  Created by Umer mac on 21/01/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit
import Cosmos

class ProfileTableViewCell: UITableViewCell {

    //MARKS:- Variables & Constants
    
    @IBOutlet weak var profileImageButton: UIButton!
    @IBOutlet weak var profileImageView: UIImageView!
    @IBOutlet weak var ratingView: CosmosView!
    
    //@IBOutlet weak var userNameLabel: UILabel!
    @IBOutlet weak var averageRating: UILabel!
    
    @IBOutlet weak var firstNameTextField: VTUITextField!
    @IBOutlet weak var lastNameTextField: VTUITextField!
    @IBOutlet weak var phoneNumberTextField: VTUITextField!
    
    @IBOutlet weak var permanentAddressTextField: VTUITextField!
    @IBOutlet weak var residanceNameTextField: VTUITextField!
    @IBOutlet weak var instituteNameTextField: VTUITextField!
    
    @IBOutlet weak var emailTextField: VTUITextField!
    @IBOutlet weak var genderTextField: VTUITextField!
    @IBOutlet weak var dateOfBirthTextField: VTUITextField!
    @IBOutlet weak var disabilityTextField: VTUITextField!
    
    @IBOutlet weak var passwordTextField: VTUITextField!
    @IBOutlet weak var passwordView: UIView!
    @IBOutlet weak var passwordVisibilityButton: UIButton!
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        permanentAddressTextField.setImageToRightView(image: #imageLiteral(resourceName: "arrow_right"), width: 14, height: 14)
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    class func instanceFromNib() -> ProfileTableViewCell {
        return UINib(nibName: "ProfileTableViewCell", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! ProfileTableViewCell
    }
    
    class func cellForTableView(tableView: UITableView, atIndexPath indexPath: IndexPath) -> ProfileTableViewCell {
        let kProfileTableViewCellIdentifier = "kProfileTableViewCellIdentifier"
        tableView.register(UINib(nibName: "ProfileTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kProfileTableViewCellIdentifier)
        
        let cell = tableView.dequeueReusableCell(withIdentifier: kProfileTableViewCellIdentifier, for: indexPath) as! ProfileTableViewCell
        
        return cell
    }
    
}
