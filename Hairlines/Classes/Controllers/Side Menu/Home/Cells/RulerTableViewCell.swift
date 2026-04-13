//
//  RulerTableViewCell.swift
//  MovebigUser
//
//  Created by Zeshan Ahmad on 28/02/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit

class RulerTableViewCell: UITableViewCell  {

    
    @IBOutlet weak var headingLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!
    @IBOutlet weak var mainPinImageView: UIImageView!
    @IBOutlet weak var collectionView: UICollectionView!
    
    @IBOutlet weak var totalTimeLabel: UILabel!
    @IBOutlet weak var totalTimePin: UIImageView!
    
    var isDurationKnown = false
    
    
    var startHour = 0
    var currentDate = Date()
    var selectedItem = 0 {
        didSet{
            collectionView.selectItem(at: IndexPath(item: selectedItem, section: 0), animated: true, scrollPosition: .centeredHorizontally)
            let totalMinsScrolled = selectedItem * 15
            let hours = Double(totalMinsScrolled)/60.0
            let remainder1 = hours.truncatingRemainder(dividingBy: 1)
            let mins = remainder1 * 60
            
            getFormattedDate(satrtHour: startHour, hours: hours, mins: mins)
            
//            valueLabel.text = "\(startHour + Int(hours) > 12 ? (startHour + Int(hours)) - 12 : startHour + Int(hours)):\(Int(mins) == 0 ? "00" : "\(Int(mins))")" + " \(startHour + Int(hours) >= 12 ? "PM" : "AM")"
//
//            if isDurationKnown {
//
//                if startHour + Int(hours) >= 23 || (Int(mins) > 0 && startHour + Int(hours) == 23)  {
//                    totalTimeLabel.text = "N/A"
//
//                } else {
//                    totalTimeLabel.text = "\(startHour + Int(hours) > 12 ? (startHour + Int(hours)) - 12 : startHour + Int(hours)):\(Int(mins) == 0 ? "00" : "\(Int(mins))")" + " \(startHour + Int(hours) >= 12 ? "PM" : "AM")"
//                }
//
//            }
            
//            valueLabel.text = "\(startHour + Int(hours)):\(Int(mins) == 0 ? "00" : "\(Int(mins))")"
//
//            if isDurationKnown {
//
//                if startHour + Int(hours) + Int(CreateJob.shared().jobDuration) >= 23 || (Int(mins) > 0 && startHour + Int(hours) + Int(CreateJob.shared().jobDuration) == 23)  {
//                   totalTimeLabel.text = "N/A"
//
//                } else {
//                    totalTimeLabel.text = "\(startHour + Int(hours) + Int(CreateJob.shared().jobDuration)):\(Int(mins) == 0 ? "00" : "\(Int(mins))")"
//                }
//
//            }
            
        }
    }
    var totalNumberOfCells = 0 {
        didSet{
            collectionView.reloadData()
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.collectionView.delegate = self
        self.collectionView.dataSource = self
        self.layoutSubviews()
        }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    class func instanceFromNib() -> RulerTableViewCell {
        let rulerCell =  UINib(nibName: "RulerTableViewCell", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! RulerTableViewCell
        rulerCell.layoutSubviews()
        rulerCell.layoutIfNeeded()
        rulerCell.calculateTime()
        rulerCell.collectionView.isScrollEnabled = true
        
        let width = (Utility.getScreenWidth() - 16) / 2
        rulerCell.collectionView.contentInset = UIEdgeInsets(top: 0, left: width, bottom: 0, right: width)
        rulerCell.collectionView.showsHorizontalScrollIndicator = false
        
        if rulerCell.totalNumberOfCells > 0 {
            rulerCell.collectionView.scrollToItem(at: IndexPath(item: 0, section: 0), at: .centeredHorizontally, animated: true)
            rulerCell.selectedItem = 0
        }

        return rulerCell
        
    }
    
    func calculateTime(selectedDate: Date = Date()) {
        let date = Date()
        var startingHour = 6
        
        if date.dayOfMonth == selectedDate.dayOfMonth {
            
            let calendar = Calendar.current
            var hour = calendar.component(.hour, from: date)
            let minutes = calendar.component(.minute, from: date)
            if minutes > 0 {
                hour += 1
            }
            
            startingHour = hour
        }
        

        if startingHour < 6 {
            return
        }
        startHour = startingHour
        print(startingHour)
        let remining = (23 - startingHour)
        print(remining)
        startingHour += remining
        print(startingHour)
        let mins = remining * 60
        totalNumberOfCells = (mins/15 ) + 1
        getFormattedDate(satrtHour: startHour, mins: 0.0)
        //valueLabel.text = "\(startHour):00"
    }
    
    func calculateScrollIndex(scrollView: UIScrollView) {
        let offSetX = scrollView.contentOffset.x + self.contentView.bounds.size.width / 2 - 12
        // offset is the value which scroll view did scroll
        //and 12 is the spacing between cell we divided it to get exact cell location
        let value = Int((offSetX/12).rounded())
        guard value < totalNumberOfCells else {
            return
        }
        
        if value < 0 {
            return
        }
        
        collectionView.scrollToItem(at: IndexPath(item: value, section: 0), at: .centeredHorizontally, animated: true)
        selectedItem = value
    }
    
    func getFormattedDate(satrtHour:Int,hours:Double = 0.0,mins:Double) {
        
        valueLabel.text = "\(startHour + Int(hours) > 12 ? (startHour + Int(hours)) - 12 : startHour + Int(hours)):\(Int(mins) == 0 ? "00" : "\(Int(mins))")" + " \(startHour + Int(hours) >= 12 ? "PM" : "AM")"
        
        if isDurationKnown {
            
            if startHour + Int(hours) >= 23 || (Int(mins) > 0 && startHour + Int(hours) == 23)  {
                totalTimeLabel.text = "N/A"
                
            } else {
                totalTimeLabel.text = "\(startHour + Int(hours) > 12 ? (startHour + Int(hours)) - 12 : startHour + Int(hours)):\(Int(mins) == 0 ? "00" : "\(Int(mins))")" + " \(startHour + Int(hours) >= 12 ? "PM" : "AM")"
            }
        }
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
    }
    
    class func cellForTableView(at tableView: UITableView,indexPath: IndexPath) -> RulerTableViewCell {
        let kLineItemTableViewCellIdentifier = "kRulerTableViewCellIdentifier"
        tableView.register(UINib(nibName: "RulerTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kLineItemTableViewCellIdentifier)
        let cell = tableView.dequeueReusableCell(withIdentifier: kLineItemTableViewCellIdentifier) as! RulerTableViewCell
        return cell
    }
    
}


extension RulerTableViewCell: UICollectionViewDelegate,UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    // MARK: - UICollectionViewDataSource Methods
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return totalNumberOfCells
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        if (indexPath.row % 4 == 0) {
            let cell = HourCollectionViewCell.cellForCollectionView(collectionView: collectionView, atIndexPath: indexPath)
            return cell
            
        } else {
            let cell = MinutesCollectionViewCell.cellForCollectionView(collectionView: collectionView, atIndexPath: indexPath)
            return cell
        }
        
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        self.selectedItem = indexPath.item
        guard indexPath.item < totalNumberOfCells else {
            return
        }
        collectionView.scrollToItem(at: indexPath, at: .centeredHorizontally, animated: true)
    }
    
    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        calculateScrollIndex(scrollView: scrollView)
    }
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        calculateScrollIndex(scrollView: scrollView)
    }
    
    // MARK: - UICollectionViewDelegateFlowLayout
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: 2, height: 45)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    
//    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
//
//        return UIEdgeInsets(top: 0, left: 10, bottom: 0, right: 10)
//    }
    
}
