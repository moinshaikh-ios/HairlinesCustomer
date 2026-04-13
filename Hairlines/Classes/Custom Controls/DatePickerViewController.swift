//
//  DatePickerViewController.swift
//  HareCut
//

import UIKit

typealias DatePickerSuccess = (_ date: Date) -> Void

class DatePickerViewController: UIViewController {
    
    // MARK: - Class Properties
    
    @IBOutlet weak var toolBar: UIToolbar! {
        didSet {
            toolBar.barTintColor = UIColor.buttonPrimary()
        }
    }
    
    @IBOutlet private weak var datePicker: UIDatePicker!
    @IBOutlet private weak var titleLabel: UILabel! {
        didSet {
            titleLabel.textColor = UIColor.black
        }
    }
    public var success: DatePickerSuccess? = nil
    public var selectedDate: Date = Date()
    
    // MARK:- View Controller Methods
    
    override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
        modalPresentationStyle = .overCurrentContext
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        
        titleLabel.text = title
        datePicker.date = selectedDate
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    // MARK:- Action Methods
    
    @IBAction func cancelButtonPressed(_ sender: UIBarButtonItem) {
        dismiss(animated: true, completion: nil)
    }
    
    @IBAction func doneButtonPressed(_ sender: UIBarButtonItem) {
        dismiss(animated: true, completion: nil)
        if let success = success {
            success(datePicker.date)
        }
    }
}
