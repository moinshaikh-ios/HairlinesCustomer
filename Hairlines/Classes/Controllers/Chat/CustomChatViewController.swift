//
//  ChatViewController.swift
//  CustomChat
//
//  Created by Umair Afzal on 2/13/18.
//  Copyright © 2018 Umair Afzal. All rights reserved.
//

import UIKit
import ObjectMapper
import IQKeyboardManagerSwift
import Alamofire
import AlamofireImage

class CustomChatViewController: UIViewController, UIScrollViewDelegate, UITableViewDelegate, UITableViewDataSource {
    
    // MARK: - Variables & Consrtants
    
    @IBOutlet weak var pickImageButton: UIButton!
    @IBOutlet weak var inputToolBarView: UIView!
    @IBOutlet weak var inputTextView: PlaceholderTextView!
    @IBOutlet weak var sendButton: UIButton!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var inputToolbarBottomConstraint : NSLayoutConstraint!
    @IBOutlet weak var cancelTableView: UITableView!
    @IBOutlet weak var cancelTableViewHeightConstraint: NSLayoutConstraint!
    
    var messages = [Message]()
   // var driver = Mapper<Driver>().map(JSONObject: [:])!
    var totalMessages: Int = 0
    let avatarImageView = UIImageView()
    var isAppDelegate = false
    var dontLoadAgain = false
    
    var pickUp = ""
    var dropOff = ""
    
    var offSet = 0
    var jobId = ""
    var receiverId = 0
    var userName = ""
    var userImage = ""
    var isPastChat = false
    var shouldAddCloseButton = false
    var isLoadingPreviosChat = false
    var shouldReloadCollectionView = false
    var participentsLabel = UILabel()
    var totalParticipents = 0
    var isFristLoad = false
    var language = [String:String]()
    
    var currentUserId = ""
    let imagePicker = UIImagePickerController()
    
    var updateCountBlock: (() -> Void)?

    var formator = DateFormatter()
    // MARK: - UIVIewController Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        //setupNavigationBarUI()
        setupViewControllerUI()
        //createChatMembersView()
        //loadPreviousChat()
        
        //        if User.shared.id == "" {
        //            currentUserId = receiverId
        //
        //        } else {
        currentUserId = User.shared.id
        //       }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        ///setupLargeNavigationbar(title: userName, detail: "", icon: nil)
        setUPNavigationbar(title: userName.localized, detail: "", viewController: self)
        loadPreviousChat()
        IQKeyboardManager.shared.toolbarConfiguration.placeholderConfiguration.showPlaceholder = false
        IQKeyboardManager.shared.enableAutoToolbar = false
        IQKeyboardManager.shared.isEnabled = false
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillDisappear(_:)), name: UIResponder.keyboardWillHideNotification, object: nil) // To detect when keyboard is going to dismiss
        
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillAppear(_:)), name: UIResponder.keyboardWillShowNotification, object: nil)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        User.shared.isChatingWithId = ""
        IQKeyboardManager.shared.isEnabled = true
        IQKeyboardManager.shared.toolbarConfiguration.placeholderConfiguration.showPlaceholder = true
        IQKeyboardManager.shared.enableAutoToolbar = true
        NotificationCenter.default.removeObserver(self)
        
        updateCountBlock?()

    }
    
    //    override func viewWillAppear(_ animated: Bool) {
    //        super.viewWillAppear(animated)
    //
    //        self.tabBarController?.tabBar.isHidden = true
    //
    //        IQKeyboardManager.sharedManager().shouldShowToolbarPlaceholder = false
    //        IQKeyboardManager.sharedManager().enableAutoToolbar = false
    //        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillDisappear), name: Notification.Name.UIKeyboardWillHide, object: nil) // To detect when keyboard is going to dismiss
    //    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        let appDelegate = UIApplication.shared.delegate as! AppDelegate
        appDelegate.delegate = self
        User.shared.isChatingWithId = User.shared.id
    }
    
    //    override func viewWillDisappear(_ animated: Bool) {
    //        super.viewWillDisappear(animated)
    //
    //        User.shared.isChatingWithId = 0
    //
    //        IQKeyboardManager.sharedManager().shouldShowToolbarPlaceholder = true
    //        IQKeyboardManager.sharedManager().enableAutoToolbar = true
    //        NotificationCenter.default.removeObserver(self)
    //    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    // MARK: - UIViewController Methods
    
    func setupViewControllerUI() {
//        self.title = "\(userName)"
        ///setupLargeNavigationbar(title: "\(userName)", detail: nil, icon: nil, imageUrl: nil, rightSpace: 80)
        setUPNavigationbar(title: "\(userName)", detail: "", viewController: self)
        self.automaticallyAdjustsScrollViewInsets = false
        //self.navigationController?.navigationBar.isTranslucent = false
        inputTextView.placeholder = "Say Something...".localized
        tableView.keyboardDismissMode = .onDrag
        tableView.backgroundColor = #colorLiteral(red: 0.9215686275, green: 0.9411764706, blue: 0.9411764706, alpha: 1)
        pickImageButton.isHidden = true // Not providing media sharing option
        
        inputTextView.delegate = self
        //        inputTextView.layer.cornerRadius = 10
        //        inputTextView.layer.borderWidth = 1.0
        inputTextView.textContainerInset = UIEdgeInsets(top: 5, left: 5, bottom: 8, right: 5)
        //        inputTextView.layer.borderColor = UIColor.black.withAlphaComponent(0.3).cgColor
        
        
        if isPastChat {
            self.inputToolBarView.isHidden = true
        }
    }
    
    func setupNavigationBarUI() {
        
        let userImageButton: UIButton = UIButton (type: UIButton.ButtonType.custom)
        userImageButton.frame = CGRect(x: 0, y: 5, width: 20, height: 20)
//        userImageButton.imageEdgeInsets = UIEdgeInsets(top: 5, left: 0, bottom: -5, right: 0)
        userImageButton.clipsToBounds = true
        userImageButton.contentMode = .scaleAspectFit
        userImageButton.layer.cornerRadius = userImageButton.frame.height / 2
        
        self.navigationController?.setupAppThemeNavigationBar()
        
        Alamofire.request(userImage).responseImage { response in
            
            if let image = response.result.value {
                //                print("image downloaded: \(image)")
                let size = CGSize(width: 30.0, height: 30.0)
                // Scale image to size disregarding aspect ratio
                let scaledImage = image.af_imageScaled(to: size)
                let circularImage = scaledImage.af_imageRoundedIntoCircle()
                
                userImageButton.setImage(circularImage, for: .normal)
                let barButton2 = UIBarButtonItem(customView: userImageButton)
                self.navigationItem.rightBarButtonItem = barButton2
                
            }
//            else {//Uncommented this section just to check -- Otherwise there is no image in user
//                let size = CGSize(width: 30.0, height: 30.0)
//                // Scale image to size disregarding aspect ratio
//                let scaledImage = #imageLiteral(resourceName: "Avatar-Active-80px").af_imageScaled(to: size)
//                let circularImage = scaledImage.af_imageRoundedIntoCircle()
//
//                userImageButton.setImage(circularImage, for: .normal)
//                let barButton2 = UIBarButtonItem(customView: userImageButton)
//                self.navigationItem.rightBarButtonItem = barButton2
//            }
        }
        
        
        
        if shouldAddCloseButton {
            let saveButton: UIButton = UIButton (type: UIButton.ButtonType.custom)
            saveButton.setTitle("Close", for: .normal)
            saveButton.setTitleColor(.white, for: .normal)
            saveButton.addTarget(self, action: #selector(self.closeButtontapped(button:)), for: UIControl.Event.touchUpInside)
            saveButton.frame = CGRect(x: 0, y: 0, width: 60, height: 30)
            let barButton = UIBarButtonItem(customView: saveButton)
            navigationItem.leftBarButtonItem = barButton
        }
    }
    
    // MARK: - UIScrollView Delegate
    
    func scrollViewDidScrollToTop(_ scrollView: UIScrollView) {
        
        //        if self.tableView.contentOffset.y <= 0 {
        //            // ScrollView is at top, Now call service to get previous messages
        //            //if messages.count < self.totalMessages {
        //                offSet = messages.count - 1
        //                self.loadEarlierMessages()
        //            //}
        //        }
    }
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        
        if self.tableView.contentOffset.y <= 0 && offSet != totalMessages - 1 {
            // ScrollView is at top, Now call service to get previous messages
            if messages.count - 1 >= offSet && !dontLoadAgain {
                offSet = messages.count - 1
                self.loadEarlierMessages()
                //loadPreviousChat()
            }
        }
    }
    
    @objc func keyboardWillAppear(_ notification : Notification) {
        if let keyboard = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue , let duration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double {
            let keyboardHeight = keyboard.cgRectValue.height
            self.inputToolbarBottomConstraint.constant = keyboardHeight
            self.scrollToBttom()
            
            UIView.animate(withDuration: duration, animations: {
                self.view.layoutIfNeeded()
            })
        }
    }
    
    @objc func keyboardWillDisappear(_ notification : Notification) {
        if let duration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double {
            self.inputToolbarBottomConstraint.constant = 0
            
            UIView.animate(withDuration: duration) {
                self.view.layoutIfNeeded()
            }
        }
        
        
        if inputTextView.text == "" {
            //pickImageButton.isHidden = false
        }
    }
    
    @objc func closeButtontapped(button : UIButton) {
        self.dismiss(animated: true, completion: nil)
    }
    
    @objc func tryAgainButton(button : UIButton) {
        //cancelTableView.isHidden = true
        //UtilitsetupHomeViewControllerer()
    }
    
    // MARK: - IBActions
    
    @IBAction func sendButtonTapped(_ sender: Any) {
        SocketIOManager.sharedInstance.sendMessage(message: inputTextView.text!, jobId: jobId, reciverId: receiverId)
        inputTextView.text = ""
        self.sendButton.isEnabled = false
        didFinishedSendingMessage()
    }
    
    @IBAction func pickImageTapped(_ sender: Any) {
        
        let alert = UIAlertController.init(title: "Select media for image".localized, message: "", preferredStyle: UIAlertController.Style.actionSheet)
        
        let galleryAction = UIAlertAction(title: "Gallery".localized, style: UIAlertAction.Style.default) { (action) in
            self.imagePicker.sourceType = .photoLibrary
            self.present(self.imagePicker, animated: true, completion: nil)
        }
        
        let cameraAction = UIAlertAction(title: "Camera".localized, style: UIAlertAction.Style.default) { (action) in
            self.imagePicker.sourceType = .camera
            self.present(self.imagePicker, animated: true, completion: nil)
        }
        
        let cancelAction = UIAlertAction(title: "Cancel".localized, style: UIAlertAction.Style.cancel)
        
        alert.addAction(galleryAction)
        alert.addAction(cameraAction)
        alert.addAction(cancelAction)
        
        present(alert, animated: true, completion: nil)
        
    }
    
    // MARK:  Private Methods
    
    func createChatMembersView() {
        let contentView = UIView(frame: CGRect(x: 0, y: 0, width: Utility.getScreenWidth(), height: 50))
        participentsLabel = UILabel(frame: CGRect(x: contentView.frame.origin.x + 10, y: 0.0, width: contentView.frame.width-10, height: contentView.frame.height))
        
        contentView.backgroundColor = UIColor.appThemeColor()
        participentsLabel.textAlignment = .center
        participentsLabel.textColor = UIColor.white
        participentsLabel.font = UIFont.appThemeFontWithSize(15.0)
        participentsLabel.numberOfLines = 0
        participentsLabel.text = "\("Total Members") (\(self.totalParticipents))"
        
        contentView.addSubview(participentsLabel)
        self.view.addSubview(contentView)
        self.view.bringSubviewToFront(contentView)
    }
    
    private func loadEarlierMessages() {
        Utility.showListLoading(viewController: self)
        
        APIClient.shared.getPreviousChat(withPackageId: jobId, offset: offSet, spId: receiverId) { (result, error) in
            Utility.hideListLoading(viewController: self)
            
            if error != nil {
                error?.showErrorBelowNavigation(viewController: self)
                
                if error?.localizedDescription == "This conversation has been ended." {
                    self.navigationController?.popViewController(animated: true)
                }
                
            } else {
                
                if let data = Mapper<Messages>().map(JSONObject: result) {
                    
                    if data.messages.count == 0  && self.messages.count == 0 {
                        var message = "start Chatting now".localized
                        
                        if self.isPastChat {
                            message = "No Chat history".localized
                        }
                        
                        Utility.emptyTableViewMessageWithImage(image: #imageLiteral(resourceName: "logo"), message: message, viewBackgroundColor:#colorLiteral(red: 0.9490196078, green: 0.9490196078, blue: 0.9490196078, alpha: 1) ,viewController: self, tableView: self.tableView)
                        self.tableView.backgroundColor = #colorLiteral(red: 0.9490196078, green: 0.9490196078, blue: 0.9490196078, alpha: 1)
                        
                    } else {
                        self.tableView.backgroundView = UIView()
                    }
                    
                    self.totalMessages = data.totalMessages
                    self.dontLoadAgain = data.messages.count == 0 ? true : false
                    
                    data.messages.append(contentsOf: self.messages)
                    self.messages = data.messages
                    //self.offSet = self.messages.count - 1
                    self.tableView.reloadData()
                }
            }
        }
    }
    
    func loadPreviousChat() {
        
        if isLoadingPreviosChat {
            return
        }
        
        isLoadingPreviosChat = true
        
        Utility.showLoading(viewController: self)
        self.inputTextView.isUserInteractionEnabled = false
        
        APIClient.shared.getPreviousChat(withPackageId: jobId, offset: offSet, spId: receiverId) { (result, error) in
            Utility.hideLoading(viewController: self)
            self.inputTextView.isUserInteractionEnabled = true
            self.isLoadingPreviosChat = false
            self.isFristLoad = true
            
            if error != nil {
                error?.showErrorBelowNavigation(viewController: self)
                
                if error?.localizedDescription == "This conversation has been ended." {
                    self.navigationController?.popViewController(animated: true)
                }
                
            } else {
                
                if let data = Mapper<Messages>().map(JSONObject: result) {
                    self.totalParticipents = data.totalParticipant
                    
                    if data.messages.count == 0  && self.messages.count == 0 {
                        var message = "You can now chat"
                        
                        if self.isPastChat {
                            message = "No Chat history"
                        }
                        
                        Utility.emptyTableViewMessageWithImage(image: #imageLiteral(resourceName: "no_notification"), message: message,viewBackgroundColor: #colorLiteral(red: 0.9490196078, green: 0.9490196078, blue: 0.9490196078, alpha: 1) ,viewController: self, tableView: self.tableView)
                        
                    } else {
                        self.tableView.backgroundView = UIView()
                    }
                    
                    //self.messages = []
                    //                    User.shared.appointmentBadgeValue = data.badgeValue
                    self.totalMessages = data.totalMessages
                    
                    if self.offSet == 0 {
                        self.messages = data.messages
                        
                    } else {
                        self.messages.append(contentsOf: data.messages)
                    }
                    
                    self.offSet  = self.messages.count - 1
                    self.tableView.reloadData()
                    self.scrollToBttom()
                    self.participentsLabel.text = "\("Total Members") (\(data.totalParticipant))"
                }
            }
        }
    }
    
    private func didFinishedSendingMessage() {
        
        // Resize TextView to default size
        DispatchQueue.main.async {
            self.inputTextView.isScrollEnabled = false
            self.inputTextView.text = " "
            //self.inputTextView.resignFirstResponder()
            self.inputTextView.frame.size.height = 45.0
            self.inputToolBarView.layoutIfNeeded()
            self.inputToolBarView.layoutSubviews()
            self.inputToolBarView.setNeedsDisplay()
            self.inputTextView.text = ""
        }
    }
    
    func scrollToBttom() {
        
        if messages.count > 0 {
            
            DispatchQueue.main.async {
                let indexPath = IndexPath(row: self.messages.count-1, section: 0)
                self.tableView.scrollToRow(at: indexPath, at: .bottom, animated: false)
            }
        }
    }
    
    func scrollToTop() {
        
        DispatchQueue.main.async {
            let indexPath = IndexPath(row: 0, section: 0)
            self.tableView.scrollToRow(at: indexPath, at: .top, animated: false)
        }
    }
}

extension CustomChatViewController {
    
    // MARK: - UITableView DataSource
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        if tableView == cancelTableView {
            return 1
            
        } else {
            if messages.count != 0 {
                self.tableView.backgroundView = UIView()
                self.tableView.backgroundView?.backgroundColor = #colorLiteral(red: 0.9490196078, green: 0.9490196078, blue: 0.9490196078, alpha: 1)
            }
            
            return messages.count
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        if messages[indexPath.row].senderType == SenderType.sp.rawValue { // Other's Messages
            
            let cell = InComingChatTableViewCell.cellForTableView(tableView: tableView, atIndexPath: indexPath)
            cell.configureCell(incomingBubbleViewBackgroundColor: UIColor.buttonPrimary(), incomingBubbleViewTextColor: .white, shouldShowProfileImage: false, messageFont: UIFont.appThemeFontWithSize(16.0))
            cell.profileImageView.isHidden = true
            cell.messageLabel.backgroundColor = .clear
            cell.nameLabel.text = messages[indexPath.row].senderName
            cell.messageLabel.text = messages[indexPath.row].body
            self.formator.dateFormat = "hh:mm a, dd-MM-YYYY"
            cell.dateLabel.text = messages[indexPath.row].formattedDate.timeStringFromUnixTime(dateFormatter: self.formator)
            return cell
            
        } else { // My messages
            
            let cell = OutGoingChatTableViewCell.cellForTableView(tableView: tableView, atIndexPath: indexPath)
            cell.configureCell(outgoingBubbleViewBackgroundColor: .white, outgoingBubbleViewTextColor: #colorLiteral(red: 0.0431372549, green: 0.007843137255, blue: 0.0431372549, alpha: 1), shouldShowProfileImage: false, messageFont: UIFont.appThemeFontWithSize(16.0))
            cell.profileImageView.isHidden = true
            cell.messageLabel.backgroundColor = .clear
            cell.nameLabel.text = ""
            cell.messageLabel.text = messages[indexPath.row].body
            self.formator.dateFormat = "hh:mm a, dd-MM-YYYY"
            cell.dateLabel.text = messages[indexPath.row].formattedDate.timeStringFromUnixTime(dateFormatter: self.formator)
            
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {

        return UIView()
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        
        if tableView == cancelTableView {
            return 54
        }
        
        return 0
        
    }
    
    // MARK: - UIScrollView Delegate
    
    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {

    }
}

extension CustomChatViewController: UITextViewDelegate {
    
    //  MARK: - UITextView Delegate
    
    func textViewDidBeginEditing(_ textView: UITextView) {
        pickImageButton.isHidden = true
    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
        
        if textView.text == "" {
            //pickImageButton.isHidden = false
        }
    }
    
    func textViewDidChange(_ textView: UITextView) {
        
        if textView.text.trimmingCharacters(in: .whitespaces).isEmpty {
            self.sendButton.isEnabled = false
            
        } else {
            self.sendButton.isEnabled = true
        }
        
        if textView.contentSize.height >= 100 { // Max height of textView
            textView.isScrollEnabled = true
            
        } else {
            textView.frame.size.height = textView.contentSize.height
            textView.isScrollEnabled = false
        }
    }
}

extension CustomChatViewController: ApplicationMainDelegate {
    
    // MARK: - ApplicationMainDelegate
    
    func didRecievejobTimeOutEvent(data: UserPushNotitfication) {
        
    }
    
    
    func didRecieveNotificationFromAdminEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveAdminCompleteJobEvent(data: UserPushNotitfication) {
        if data.jobId == self.jobId {
            self.navigationController?.popViewController(animated: true)
        }
    }
    
    func didRecieveSpOfferAcceptedEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpOfferRejectedEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpOnWayEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpArrivedEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpStartJobEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpCompleteJobEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpCancelJobEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpResumeJobEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpPauseJobEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpLocationTrackingEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveSpAddLineItemEvent(data: UserPushNotitfication) {
        
    }
    func didRecieveSpUpdateLineItemEvent(data: UserPushNotitfication) {
        
    }
    func didRecieveSpConsultServiceEvent(data: UserPushNotitfication) {
        
    }
    func didRecieveSpDeleteLineItemEvent(data: UserPushNotitfication) {
        
    }
    
    
    func didBecomeActive() {
        self.offSet = 0
        loadPreviousChat()
    }
    
    // MARK: - ApplicationMainDelegate

    func didReceiveNewMessageEvent(message: Message) {
        
        if jobId != self.jobId {
            return
        }
        
        if message.senderType == SenderType.sp.rawValue {
            SocketIOManager.sharedInstance.markMessageAsRead(messageId: message.id)
        }
        
        messages.append(message)
        self.tableView.reloadData()
        self.scrollToBttom()
    }
}

extension CGSize {
    func sizeByDelta(dw:CGFloat, dh:CGFloat) -> CGSize {
        return CGSize(width: self.width + dw, height: self.height + dh)
    }
}

class TriangleView : UIView {
    
    var fillColor = UIColor.buttonPrimary().cgColor
    
    override init(frame: CGRect) {
        super.init(frame: frame)
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        
        context.beginPath()
        context.move(to: CGPoint(x: rect.minX, y: rect.minY))
        context.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        context.addLine(to: CGPoint(x: (rect.maxX), y: rect.minY))
        
        context.setFillColor(fillColor)
        context.fillPath()
    }
}


