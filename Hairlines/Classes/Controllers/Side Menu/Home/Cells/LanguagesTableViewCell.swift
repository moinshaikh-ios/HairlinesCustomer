//
//  LanguagesTableViewCell.swift
//  TradesMen
//
//  Created by Umer mac on 25/02/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit

class LanguagesTableViewCell: UITableViewCell {
    
    //MARKS:- Variables & Constants
    
    @IBOutlet weak var collectionView: UICollectionView!
    var languages = [SelectedLanguage]()
    
    //MARKS:- UITableViewCell Methods

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        collectionView.delegate = self
        collectionView.dataSource = self
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    class func instanceFromNib() -> LanguagesTableViewCell {
        return UINib(nibName: "LanguagesTableViewCell", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! LanguagesTableViewCell
    }
    
}

extension LanguagesTableViewCell: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    // MARK: - UICollectionView DataSource
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return  languages.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell = LanguageCollectionViewCell.cellForCollectionView(collectionView: collectionView, indexPath: indexPath)
        let lang = languages[indexPath.row]
        cell.languageNameLabel.text = lang.languageName
        cell.languageProfiecencyLabel.text = lang.proficiencyLevel
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top:0.0 , left: 0.0, bottom: 0.0, right: 10.0)
    }
    
    // MARK: - UICollectionView Delegate
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {

    }
    
    // MARK: - UICollectionViewDelegateFlowLayout
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: 120, height: 60)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 10.0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
}
