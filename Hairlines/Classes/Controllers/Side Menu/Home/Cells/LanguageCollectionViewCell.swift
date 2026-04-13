//
//  LanguageCollectionViewCell.swift
//  TradesMen Worker
//
//  Created by Umer mac on 14/01/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit

//MARKS:- Variables & Constants


class LanguageCollectionViewCell: UICollectionViewCell {
    
    //MARKS:- Variables & Constants
    @IBOutlet weak var languageNameLabel: UILabel!
    @IBOutlet weak var languageProfiecencyLabel: UILabel!
        
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    
    class func cellForCollectionView(collectionView: UICollectionView, indexPath: IndexPath) -> LanguageCollectionViewCell {
        let kLanguageCollectionViewCellIdentifier = "kLanguageCollectionViewCellIdentifier"
        collectionView.register(UINib(nibName: "LanguageCollectionViewCell", bundle: Bundle.main), forCellWithReuseIdentifier: kLanguageCollectionViewCellIdentifier)
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: kLanguageCollectionViewCellIdentifier, for: indexPath) as! LanguageCollectionViewCell
        return cell
    }

}
