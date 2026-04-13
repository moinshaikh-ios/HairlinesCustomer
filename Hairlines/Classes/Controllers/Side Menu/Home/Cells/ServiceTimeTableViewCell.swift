//
//  ServiceTimeTableViewCell.swift
//  MovebigUser
//
//  Created by Zeshan Ahmad on 27/02/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit

protocol ServiceTimeTableViewCellDelegate {
    func didSelectedJobDuration(hours:Int)
}

class ServiceTimeTableViewCell: UITableViewCell {
    @IBOutlet weak var notSureButton: UIButton!
    @IBOutlet weak var selectHoursButton: UIButton!
    @IBOutlet weak var collectionView: UICollectionView!
    
    var selectedIndexPath:IndexPath!
    var isSelectedByDefault = false
    var notSure = true
    var delegate:ServiceTimeTableViewCellDelegate?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    
    class func instanceFromNib() -> ServiceTimeTableViewCell {
        return  UINib(nibName: "ServiceTimeTableViewCell", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! ServiceTimeTableViewCell
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    func setupView() {
        
        collectionView.delegate = self
        collectionView.dataSource = self
        
        if notSure {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.01) {
                self.notSureButton.backgroundColor = UIColor.placeholderActive()
                self.notSureButton.setTitleColor(UIColor.ButtonTextColor(), for: .normal)
                self.notSureButton.setImage(#imageLiteral(resourceName: "filled_radio"), for: .normal)
                
                self.selectHoursButton.backgroundColor = .white
                self.selectHoursButton.setTitleColor(UIColor.placeholderActive(), for: .normal)
                self.selectHoursButton.setImage(#imageLiteral(resourceName: "unfilled_radio"), for: .normal)
                self.selectHoursButton.layer.borderWidth = 1.5
                self.selectHoursButton.layer.borderColor = UIColor.descriptionTextLight().cgColor
                CreateJob.shared().jobDuration = 1
                CreateJob.shared().isJObDurationSure = false
                self.delegate?.didSelectedJobDuration(hours: 1)
            }
            
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.01) {
                self.selectHoursButton.backgroundColor = UIColor.placeholderActive()
                self.selectHoursButton.setTitleColor(UIColor.ButtonTextColor(), for: .normal)
                self.selectHoursButton.setImage(#imageLiteral(resourceName: "filled_radio"), for: .normal)
                
                self.notSureButton.backgroundColor = UIColor.white
                self.notSureButton.setTitleColor(UIColor.placeholderActive(), for: .normal)
                self.notSureButton.setImage(#imageLiteral(resourceName: "unfilled_radio"), for: .normal)
                self.notSureButton.layer.borderWidth = 1.5
                self.notSureButton.layer.borderColor = UIColor.descriptionTextLight().cgColor
                CreateJob.shared().jobDuration = 1
                CreateJob.shared().isJObDurationSure = true
                self.delegate?.didSelectedJobDuration(hours: 1)
            }
        }
    }
    
    class func cellForTableView(at tableView: UITableView,indexPath: IndexPath) -> ServiceTimeTableViewCell {
        let kLineItemTableViewCellIdentifier = "kServiceTimeTableViewCellIdentifier"
        tableView.register(UINib(nibName: "ServiceTimeTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kLineItemTableViewCellIdentifier)
        let cell = tableView.dequeueReusableCell(withIdentifier: kLineItemTableViewCellIdentifier) as! ServiceTimeTableViewCell
        return cell
    }
}

extension ServiceTimeTableViewCell: UICollectionViewDelegate,UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    // MARK: - UICollectionViewDataSource Methods
    
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 8
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
   
        let cell = UserJobCollectionViewCell.cellForCollectionView(collectionView: collectionView, atIndexPath: indexPath)
        cell.valueLabel.text = "\(indexPath.row + 1)"
        
        if cell.isSelected {
            cell.cellCircleView.backgroundColor = UIColor.placeholderActive()
            cell.valueLabel.textColor = .white
            
        } else {
            cell.cellCircleView.borderWidth = 0.5
            cell.cellCircleView.borderColor = UIColor.descriptionTextLight()
            cell.cellCircleView.backgroundColor = .white
            cell.valueLabel.textColor = UIColor.placeholderActive()
        }
            return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        if(indexPath.row == 0 && !isSelectedByDefault){
            cell.isSelected = true
            collectionView.selectItem(at: indexPath, animated: true, scrollPosition: .centeredHorizontally)
            isSelectedByDefault = true
            self.selectedIndexPath = indexPath
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.scrollToItem(at: indexPath, at: .centeredHorizontally, animated: true)
        self.selectedIndexPath = indexPath
        CreateJob.shared().jobDuration = Double(indexPath.item + 1)
        CreateJob.shared().isJObDurationSure = true
        delegate?.didSelectedJobDuration(hours: indexPath.item + 1)
    }
    // MARK: - UICollectionViewDelegateFlowLayout
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: 60, height: 50)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 0, left: 10, bottom: 0, right: 10)
    }
    
}
