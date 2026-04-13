//
//  UserJobDetailTableViewCell.swift
//  MovebigUser
//
//  Created by Zeshan Ahmad on 28/02/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit

protocol UserJobDetailTableViewCellDelegate {
    func didSelectedItemAt(indexPath:IndexPath)
}

class UserJobDetailTableViewCell: UITableViewCell {

    @IBOutlet weak var titleTextLabel: UILabel!
    @IBOutlet weak var collectionView: UICollectionView!
    var selectedIndexPath:IndexPath!
    var isSelectedByDefault = false
    var isDateCell = false
    var dates = [CalendarDate]()
    var delegate: UserJobDetailTableViewCellDelegate?
    
    
    override func awakeFromNib() {
        super.awakeFromNib()

        self.layoutSubviews()
        self.collectionView.layoutSubviews()
        
            self.collectionView.delegate = self
            self.collectionView.dataSource = self
            self.collectionView.isScrollEnabled = false
        
            let swipeLeft = UISwipeGestureRecognizer(target: self, action: #selector(self.handleGesture))
            swipeLeft.direction = .left
            self.collectionView.addGestureRecognizer(swipeLeft)
            let swipeRight = UISwipeGestureRecognizer(target: self, action: #selector(self.handleGesture))
            swipeRight.direction = .right
            self.collectionView.addGestureRecognizer(swipeRight)

    }
    
    override func layoutSubviews() {
        super.layoutSubviews()

    }
    
    class func instanceFromNib() -> UserJobDetailTableViewCell {
        return  UINib(nibName: "UserJobDetailTableViewCell", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! UserJobDetailTableViewCell
    }
    
    class func cellForTableView(at tableView: UITableView,indexPath: IndexPath) -> UserJobDetailTableViewCell {
        let kLineItemTableViewCellIdentifier = "kUserJobDetailTableViewCellIdentifier"
        tableView.register(UINib(nibName: "UserJobDetailTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kLineItemTableViewCellIdentifier)
        let cell = tableView.dequeueReusableCell(withIdentifier: kLineItemTableViewCellIdentifier) as! UserJobDetailTableViewCell
        return cell
    }
    
    @objc func handleGesture(gesture: UISwipeGestureRecognizer) -> Void {
        if gesture.direction == UISwipeGestureRecognizer.Direction.right {
            print("Swipe Right")
            if(collectionView.numberOfItems(inSection: 0) > selectedIndexPath.row - 1){
                if selectedIndexPath.row < 1 {
                    return
                }
                let indexPath = IndexPath(item: selectedIndexPath.row - 1, section: 0)
                collectionView.selectItem(at: indexPath, animated: true, scrollPosition: .centeredHorizontally)
                selectedIndexPath = indexPath
                delegate?.didSelectedItemAt(indexPath: indexPath)
                collectionView.scrollToItem(at: (indexPath), at: .centeredHorizontally, animated: true)
            }else{
                return
            }
            
        }
        else if gesture.direction == UISwipeGestureRecognizer.Direction.left {
            
            if(collectionView.numberOfItems(inSection: 0) > (selectedIndexPath.row + 1)){
                if selectedIndexPath.row > dates.count - 1 {
                    return
                }
                let indexPath = IndexPath(item: selectedIndexPath.row + 1, section: 0)
                
                collectionView.selectItem(at: indexPath, animated: true, scrollPosition: .centeredHorizontally)
                selectedIndexPath = indexPath
                delegate?.didSelectedItemAt(indexPath: indexPath)
                collectionView.scrollToItem(at: (indexPath), at: .centeredHorizontally, animated: true)
            } else {
                
                return
            }
            
        }
        
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    
   

}

extension UserJobDetailTableViewCell: UICollectionViewDelegate,UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    // MARK: - UICollectionViewDataSource Methods
    
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return dates.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if(isDateCell) {
            let cell = UserJobDateSelectorCollectionViewCell.cellForCollectionView(collectionView: collectionView, atIndexPath: indexPath)
            cell.dayLabel.text = dates[indexPath.row].day
            cell.dayNameLabel.text = dates[indexPath.row].dayName
            cell.monthLabel.text = dates[indexPath.row].monthName
            
            return cell
            
        } else {
        let cell = UserJobCollectionViewCell.cellForCollectionView(collectionView: collectionView, atIndexPath: indexPath)
        
            return cell
            
        }
        
    }
    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        if(indexPath.row == 0 && !isSelectedByDefault) {
            cell.isSelected = true
            collectionView.selectItem(at: indexPath, animated: true, scrollPosition: .centeredHorizontally)
            isSelectedByDefault = true
            self.selectedIndexPath = indexPath
            collectionView.scrollToItem(at: (indexPath), at: .centeredHorizontally, animated: true)
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.scrollToItem(at: indexPath, at: .centeredHorizontally, animated: true)
        self.selectedIndexPath = indexPath
        delegate?.didSelectedItemAt(indexPath: indexPath)
    }
    // MARK: - UICollectionViewDelegateFlowLayout
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: 70, height: 70)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        let width = (Utility.getScreenWidth() - 21) / 2
        //self.collectionView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        return UIEdgeInsets(top: 0, left: width, bottom: 0, right: width)
    }
    
}
