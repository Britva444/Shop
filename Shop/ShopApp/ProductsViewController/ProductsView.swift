import UIKit
import SnapKit

final class ProductsView: UIView {
    
    //MARK: - Fillter Collection
    
    let filterProductsCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumInteritemSpacing = 10
        
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .clear
        cv.showsHorizontalScrollIndicator = false
        cv.contentInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        cv.register(FilterCell.self, forCellWithReuseIdentifier: FilterCell.id)
        return cv
    }()
    
    //MARK: - Products Collection
    
    let productsCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 16
        layout.minimumInteritemSpacing = 12
        
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .systemGroupedBackground
        cv.showsVerticalScrollIndicator = false
        cv.contentInset = UIEdgeInsets(top: 16, left: 16, bottom: 24, right: 16)
        cv.register(ProductCell.self, forCellWithReuseIdentifier: ProductCell.id)
        return cv
    }()
    
    //MARK: - Cart Button
    
    let cartButton: UIButton = {
        let b = UIButton(type: .system)
        b.setImage(UIImage(systemName: "cart"), for: .normal)
        b.tintColor = .white
        b.backgroundColor = .lightGray
        b.layer.cornerRadius = 25
        b.alpha = 0.9
        b.clipsToBounds = true
        return b
    }()
    
    //MARK: - Search Button
    
    let searchButton: UIButton = {
        let b = UIButton(type: .system)
        b.setImage(UIImage(systemName: "magnifyingglass"), for: .normal)
        b.tintColor = .white
        b.backgroundColor = .lightGray
        b.layer.cornerRadius = 25
        b.alpha = 0.9
        b.clipsToBounds = true
        return b
    }()
    
    //MARK: - Badge
    
    private let badgeLabel: UILabel = {
        let l = UILabel()
        l.font = UIFont.systemFont(ofSize: 10, weight: .bold)
        l.backgroundColor = .systemRed
        l.textColor = .white
        l.textAlignment = .center
        l.layer.cornerRadius = 10
        l.clipsToBounds = true
        l.isHidden = true
        return l
    }()
    
    //MARK: - Init
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        backgroundColor = .systemBackground
        
        setupUI()
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    //MARK: - Setup
    
    private func setupUI() {
        [filterProductsCollectionView, productsCollectionView, searchButton, cartButton, badgeLabel]
            .forEach { addSubview($0) }
        
        filterProductsCollectionView.snp.makeConstraints { make in
            make.top.equalTo(safeAreaLayoutGuide)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(40)
        }
        
        productsCollectionView.snp.makeConstraints { make in
            make.top.equalTo(filterProductsCollectionView.snp.bottom).offset(8)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
        }
        
        searchButton.snp.makeConstraints { make in
            make.leading.equalToSuperview().inset(12)
            make.bottom.equalTo(safeAreaLayoutGuide)
            make.height.equalTo(60)
            make.width.equalTo(100)
        }
        
        cartButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(12)
            make.bottom.equalTo(safeAreaLayoutGuide)
            make.height.equalTo(60)
            make.width.equalTo(100)
        }
        
        badgeLabel.snp.makeConstraints { make in
            make.centerX.equalTo(cartButton.snp.trailing).offset(-8)
            make.centerY.equalTo(cartButton.snp.top).offset(8)
            make.height.width.equalTo(20)
        }
    }
}

extension ProductsView {
    
    func updateBadge(count: Int) {
        if count > 0 {
            badgeLabel.text = "\(count)"
            badgeLabel.isHidden = false
        } else {
            badgeLabel.isHidden = true
        }
    }
}



