//
//  NewMemberTableViewCell.swift
//  Hairlines
//
//  Created by Akbar Khan on 23/09/2020.
//  Copyright © 2020 HareCut. All rights reserved.
//

import UIKit
import ObjectMapper

protocol memberTableViewCellDelegate {
    func memberCellTapped(cell: NewMemberTableViewCell, id: String, name: String)
}
protocol EditMemberTableViewCellDelegate {
    func editMamberButtonTapped(_ sender: UIButton)
}

class NewMemberTableViewCell: UITableViewCell {

    var delegate: memberTableViewCellDelegate?
    var memberDelegate: EditMemberTableViewCellDelegate?

    @IBOutlet weak var titleView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var toggleSectionbutton: UIButton!

    @IBOutlet weak var tableView: SelfSizedTableView!
    @IBOutlet weak var tableViewHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var tableViewTopConstraint: NSLayoutConstraint!

    // EXISTING (DO NOT TOUCH)
    var dataSource = Mapper<MembersFound>().map(JSON: [:])!

    // 🔥 NEW
    var dropdownType: DropdownType = .members
    var simpleStringData: [String] = []

    override func awakeFromNib() {
        super.awakeFromNib()
        tableView.delegate = self
        tableView.dataSource = self
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }

    class func instanceFromNib() -> NewMemberTableViewCell {
        return UINib(nibName: "NewMemberTableViewCell", bundle: nil)
            .instantiate(withOwner: nil, options: nil)[0] as! NewMemberTableViewCell
    }
    
    class func cellForTableView(at tableView: UITableView,indexPath: IndexPath) -> NewMemberTableViewCell {
        let kJobDetailSelectDateTableViewCellIdentifier = "kNewMemberTableViewCell"
        tableView.register(UINib(nibName: "NewMemberTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kJobDetailSelectDateTableViewCellIdentifier)
        let cell = tableView.dequeueReusableCell(withIdentifier: kJobDetailSelectDateTableViewCellIdentifier) as! NewMemberTableViewCell
        return cell
    }
    

    @objc func editMemberButtonTapped(_ sender: UIButton) {
        memberDelegate?.editMamberButtonTapped(sender)
    }
}

// MARK: - TABLEVIEW
extension NewMemberTableViewCell: UITableViewDelegate, UITableViewDataSource {

    func numberOfSections(in tableView: UITableView) -> Int {
        return dropdownType == .members ? 2 : 1
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {

        switch dropdownType {
        case .members:
            return section == 0 ? 1 : dataSource.membersFound.count
        case .facilityType, .facilitySqFt:
            return simpleStringData.count
        }
    }

    func tableView(_ tableView: UITableView,
                   cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let cell = MemberListTableViewCell.cellForTableView(at: tableView, indexPath: indexPath)
        cell.selectionStyle = .none
        cell.memberEditButton.isHidden = true

        switch dropdownType {

        case .members:
            if indexPath.section == 0 {
                cell.titleLabel.text = "Myself"
            } else {
                let member = dataSource.membersFound[indexPath.row]
                cell.titleLabel.text = "\(member.memberFirstName) \(member.memberLastName)"
                cell.memberEditButton.isHidden = false
                cell.memberEditButton.tag = indexPath.row
                cell.memberEditButton.addTarget(self,
                                                action: #selector(editMemberButtonTapped(_:)),
                                                for: .touchUpInside)
            }

        case .facilityType, .facilitySqFt:
            cell.titleLabel.text = simpleStringData[indexPath.row]
        }

        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {

        switch dropdownType {

        case .members:
            if indexPath.section == 0 {
                CreateJob.shared().serviceFor = 0
                delegate?.memberCellTapped(cell: self, id: "", name: "Myself")
                CreateJob.shared().memberId = ""
            } else {
                CreateJob.shared().serviceFor = 1
                let member = dataSource.membersFound[indexPath.row]
                delegate?.memberCellTapped(cell: self, id: member.id, name: member.memberFirstName)
                CreateJob.shared().memberId = member.id
            }

        case .facilityType, .facilitySqFt:
            let value = simpleStringData[indexPath.row]
            delegate?.memberCellTapped(cell: self, id: value, name: value)
        }

        tableViewHeightConstraint.constant = 0
        toggleSectionbutton.setImage(#imageLiteral(resourceName: "arrow_down copy"), for: .normal)
    }
}



enum DropdownType {
    case members
    case facilityType
    case facilitySqFt
}


extension UIView {
    func parentCell<T: UITableViewCell>() -> T? {
        var view = self
        while let superview = view.superview {
            if let cell = superview as? T {
                return cell
            }
            view = superview
        }
        return nil
    }
}
