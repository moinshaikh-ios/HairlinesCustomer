//
//  VoiceCallViewController.swift
//  GetTighenUp
//
//  Created by Razi Tiwana on 04/01/2020.
//  Copyright © 2020 HareCut. All rights reserved.
//

import UIKit

import AVFoundation
import PushKit
import CallKit
import TwilioVoice
import ObjectMapper

class VoiceCallViewController: UIViewController {
    
    @IBOutlet weak var cancelCallButton: UIButton!
    @IBOutlet weak var profileImageView: UIImageView!
    
    @IBOutlet weak var userNameLabel: UILabel!
    
    @IBOutlet weak var muteButton: UIButton!
    @IBOutlet weak var speakerButton: UIButton!
    
    var toSpeaker = true
    
    let appDelegate = UIApplication.shared.delegate as! AppDelegate
    
    var callSID: String?
    
    var lastCallData: TwillioCallData?
    
    var launchedToMakeCall = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        toggleUIState(isEnabled: true, showCallControl: false)
        
        appDelegate.voiceCalldelegate = self
        
        // Make Call
        if launchedToMakeCall {
            makeCall()
        }
        
        updateViewController()
        
        profileImageView.layer.cornerRadius = profileImageView.frame.height/2
        profileImageView.layer.masksToBounds = true
        
        if let callSID = callSID {
            fetchUserData(callSid: callSID)
        }
    }
    
    deinit {
        if let call = appDelegate.activeCall {
            appDelegate.userInitiatedDisconnect = true
            appDelegate.performEndCallAction(uuid: call.uuid)
        }
    }
    
    func toggleUIState(isEnabled: Bool, showCallControl: Bool) {
        cancelCallButton.isEnabled = isEnabled
        
        muteButton.isHidden = !showCallControl
        speakerButton.isHidden = !showCallControl
    }
    
    @IBAction func muteButtonPressed(_ sender: UIButton?) {
        if let call = appDelegate.activeCall {
            call.isMuted = !call.isMuted
            
            let image = call.isMuted ? #imageLiteral(resourceName: "icon_mute") : #imageLiteral(resourceName: "icon_microphone")
            sender?.setImage(image, for: .normal)
        }
    }
    
    @IBAction func speakerButtonButtonPressed(_ sender: UIButton?) {
        toSpeaker = !toSpeaker
        
        let image = toSpeaker ? #imageLiteral(resourceName: "icon_sound") : #imageLiteral(resourceName: "icon_no_sound")
        sender?.setImage(image, for: .normal)
        
        appDelegate.toggleAudioRoute(toSpeaker: toSpeaker)
    }
    
    @IBAction func cancelCallButtonPressed(_ sender: Any?) {
        if let call = appDelegate.activeCall {
            appDelegate.userInitiatedDisconnect = true
            appDelegate.performEndCallAction(uuid: call.uuid)
        }
        
        self.dismiss(animated: true, completion: nil)
    }
    
    func updateViewController() {
        // Set user Profile
        if let callerUserImage = lastCallData?.callerProfileImage, let url = URL(string: callerUserImage) {
            profileImageView.af_setImage(withURL: url)
        }
        // Set name
        userNameLabel.text = lastCallData?.callerName
    }
    
    func makeCall() {
        
        let uuid = UUID()
        let handle = "Voice Bot"
        
        self.checkRecordPermission { (permissionGranted) in
            if (!permissionGranted) {
                let alertController: UIAlertController = UIAlertController(title: "Hairlines",
                                                                           message: "Microphone permission not granted",
                                                                           preferredStyle: .alert)
                
                let continueWithMic: UIAlertAction = UIAlertAction(title: "Continue without microphone",
                                                                   style: .default,
                                                                   handler: { (action) in
                                                                    self.appDelegate.performStartCallAction(uuid: uuid, handle: handle)
                })
                alertController.addAction(continueWithMic)
                
                let goToSettings: UIAlertAction = UIAlertAction(title: "Settings",
                                                                style: .default,
                                                                handler: { (action) in
                                                                    UIApplication.shared.open(URL(string: UIApplication.openSettingsURLString)!,
                                                                                              options: [UIApplication.OpenExternalURLOptionsKey.universalLinksOnly: false],
                                                                                              completionHandler: nil)
                })
                alertController.addAction(goToSettings)
                
                let cancel: UIAlertAction = UIAlertAction(title: "Cancel",
                                                          style: .cancel,
                                                          handler: { (action) in
                                                            self.toggleUIState(isEnabled: true, showCallControl: false)
                })
                alertController.addAction(cancel)
                
                self.present(alertController, animated: true, completion: nil)
            } else {
                self.appDelegate.performStartCallAction(uuid: uuid, handle: handle)
            }
        }
    }
    
    func checkRecordPermission(completion: @escaping (_ permissionGranted: Bool) -> Void) {
        let permissionStatus: AVAudioSession.RecordPermission = AVAudioSession.sharedInstance().recordPermission
        
        switch permissionStatus {
        case AVAudioSession.RecordPermission.granted:
            // Record permission already granted.
            completion(true)
            break
        case AVAudioSession.RecordPermission.denied:
            // Record permission denied.
            completion(false)
            break
        case AVAudioSession.RecordPermission.undetermined:
            // Requesting record permission.
            // Optional: pop up app dialog to let the users know if they want to request.
            AVAudioSession.sharedInstance().requestRecordPermission({ (granted) in
                completion(granted)
            })
            break
        default:
            completion(false)
            break
        }
    }
    
    func fetchUserData(callSid: String) {
        APIClient.shared.twilioFetchCallData(callSID: callSid) { (result, error) in
            
            if error == nil {
                
                if let data = Mapper<TwillioCallData>().map(JSONObject: result) {
                    self.lastCallData = data
                    self.updateViewController()
                }
                
            }
        }
    }
    
}

extension VoiceCallViewController: TwilioVoiceCallDelegate {
    
    
    // MARK: TVOCallDelegate
    func callDidStartRinging() {
//        self.placeCallButton.setTitle("Ringing", for: .normal)
         NSError.showErrorWithMessage(message: "Call Did Start Ringing", viewController: self, type: .success)
    }
    
    func callDidConnect() {
        NSLog("callDidConnect:")
        
//        self.placeCallButton.setTitle("Hang Up", for: .normal)
        NSError.showErrorWithMessage(message: "Call Connected!", viewController: self, type: .success)
              
        toggleUIState(isEnabled: true, showCallControl: true)
    }
    
    func callisReconnecting() {
        NSLog("call:isReconnectingWithError:")
        
//        self.placeCallButton.setTitle("Reconnecting", for: .normal)
        
        NSError.showErrorWithMessage(message: "Call is Reconnecting...", viewController: self, type: .error)
        
        toggleUIState(isEnabled: false, showCallControl: false)
    }
    
    func callDidReconnect() {
        NSLog("callDidReconnect:")
        
//        self.placeCallButton.setTitle("Hang Up", for: .normal)
        
        NSError.showErrorWithMessage(message: "Call Reconnected", viewController: self, type: .success)
        
        toggleUIState(isEnabled: true, showCallControl: true)
    }
    
    func callDisconnected() {
        
        toggleUIState(isEnabled: true, showCallControl: false)
        
        NSError.showErrorWithMessage(message: "Call Disconnected", viewController: self, type: .error)
        
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + 2) {
            self.dismiss(animated: true, completion: nil)
        }
    }
    
    // MARK: CXProviderDelegate
    
    func providerPerformStartCallVoiceCall() {
        NSLog("provider:performStartCallAction:")
        
        toggleUIState(isEnabled: false, showCallControl: false)
    }
}
