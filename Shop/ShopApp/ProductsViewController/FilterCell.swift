import UIKit
import SnapKit

final class FilterCell: UICollectionViewCell {
    
    //MARK: - FilterIdCell
    
    static let id = "FilterCell"
    
    //MARK: - UI
    
    private let titleLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 18, weight: .medium)
        l.textAlignment = .center
        l.numberOfLines = 1
        l.textColor = .white
        return l
    }()
    
    //MARK: - Init
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        contentView.addSubview(titleLabel)
        contentView.layer.cornerRadius = 18
        
        titleLabel.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(top: 6, left: 10, bottom: 6, right: 10))
        }
        
        filterStyle(selected: false)
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    //MARK: - FilterStyle
    
    private func filterStyle(selected: Bool) {
        let color = UIColor.lightGray
        
        if selected {
            contentView.backgroundColor = .gray
            titleLabel.textColor = .secondaryLabel
        } else {
            contentView.backgroundColor = color
            titleLabel.textColor = .white
        }
    }
    
    //MARK: - Configuration
    
    func configure(filter: FilterType, isActive: Bool) {
        titleLabel.text = filter.rawValue
        filterStyle(selected: isActive)
    }
}







