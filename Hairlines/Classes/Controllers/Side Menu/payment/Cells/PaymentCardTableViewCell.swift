//
//  LCPaymentCardTableViewCell.swift
//  Labour Choice
//
//  Created by Umair on 11/07/2017.
//  Copyright © 2017 talha. All rights reserved.
//

import UIKit

protocol PaymentCardTableViewCellDelegate {
    func didTapOkButton(cell: PaymentCardTableViewCell)
}

class PaymentCardTableViewCell: UITableViewCell {

    @IBOutlet weak var okButton: UIButton!
    @IBOutlet weak var editButton: UIButton!
    
    @IBOutlet weak var cardTypeLabel: UILabel!
    @IBOutlet weak var cardNoLabel: UILabel!
    
    @IBOutlet weak var paymentTitleLabel: UILabel!
    @IBOutlet weak var cardTypeImageView: UIImageView!

    var delegate: PaymentCardTableViewCellDelegate?

    override func awakeFromNib() {
        super.awakeFromNib()

        self.selectionStyle = .none
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

    @IBAction func okButtonTapped(_ sender: Any) {
        delegate?.didTapOkButton(cell: self)
    }

    class func cellForTableView(tableView: UITableView, atIndexPath indexPath: IndexPath) -> PaymentCardTableViewCell {
        let kPaymentCardTableViewCellIdentifier = "kPaymentCardTableViewCellIdentifier"
        tableView.register(UINib(nibName: "PaymentCardTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kPaymentCardTableViewCellIdentifier)

        let cell = tableView.dequeueReusableCell(withIdentifier: kPaymentCardTableViewCellIdentifier, for: indexPath) as! PaymentCardTableViewCell

        return cell
    }
}
