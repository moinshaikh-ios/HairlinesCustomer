//
//  ServicesTableViewCell.swift
//  TradesMen Worker
//
//  Created by Umer mac on 10/01/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit
import Cosmos

class WorkerTableViewCell: UITableViewCell {

    @IBOutlet weak var innerView: UIView!
    @IBOutlet weak var priceLabel: UILabel!
    @IBOutlet weak var checkBoxButton: UIButton!
    @IBOutlet weak var checkBoxSelectionButton: UIButton!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var profileImageView: UIImageView!
    @IBOutlet weak var ratingView: CosmosView!
    @IBOutlet weak var ratingLabel: UILabel!
    @IBOutlet weak var jobDoneLabel: UILabel!
    @IBOutlet weak var distanceLabel: UILabel!
    @IBOutlet weak var distanceTitleLabel: UILabel!
    @IBOutlet weak var findMoreButton: UIButton!
    @IBOutlet weak var findMoreStackView: UIStackView!
    
//    var seconds = 0
//    var timer : Timer?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
//        innerView.layer.applyShadow()
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
//    func configureCellForTimer(indexPath : IndexPath, mover : SP) -> WorkerTableViewCell {
//        print(mover.status)
//        assignTextToTimerLabel()
//
//        seconds = Int(mover.timeSpendOnJob)
//
//        if mover.timeSpendOnJob == 0 { // job has not started yet
//            // No need to show timer
//
//        } else if mover.isJobPaused && mover.timeSpendOnJob > 0 {
//            // mover has paused his job
//            timer?.invalidate()
//            timer = nil
//            assignTextToTimerLabel()
//
//        } else if mover.timeSpendOnJob > 0 && !mover.isJobPaused { // Mover has started his job
//            self.runTimer(jobStartTime: mover.timeSpendOnJob)
//        }
//
//        return self
//    }
    
//    func runTimer(jobStartTime : Double) {
//        //seconds = Int(jobStartTime)
//        if self.timer == nil {
//            self.timer = Timer.scheduledTimer(timeInterval: 1, target: self,   selector: (#selector(self.updateTimerLabel(timer:))), userInfo: ["seconds" : seconds], repeats: true)
//        } else {
//            self.timer?.invalidate()
//            self.timer = nil
//            self.timer = Timer.scheduledTimer(timeInterval: 1, target: self,   selector: (#selector(self.updateTimerLabel(timer:))), userInfo: ["seconds" : seconds], repeats: true)
//        }
//    }
    
//    @objc func updateTimerLabel(timer:Timer) {
//        seconds += 1
//        assignTextToTimerLabel()
//    }
    
//    func assignTextToTimerLabel() {
//        let hours = seconds / 3600
//        let minutes = (seconds % 3600) / 60
//        let newSeconds = (seconds % 3600) % 60
//
//        self.priceLabel.text = String(format:"%02i:%02i:%02i", hours, minutes, newSeconds)
//    }
    
    
    class func cellForRow(for tableView: UITableView, at indexPath: IndexPath) -> WorkerTableViewCell {
        let kWorkerTableViewCellIdentifier = "kWorkerTableViewCellIdentifier"
        tableView.register(UINib(nibName: "WorkerTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kWorkerTableViewCellIdentifier)
        let cell = tableView.dequeueReusableCell(withIdentifier: kWorkerTableViewCellIdentifier, for: indexPath) as! WorkerTableViewCell
        cell.selectionStyle = .none
        return cell
    }
}
