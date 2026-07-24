import UIKit
import SnapKit

final class ScanView: UIView {
    
    let scanImage: UIImageView = {
        let i = UIImageView()
        i.contentMode = .scaleAspectFit
        i.clipsToBounds = true
        i.backgroundColor = .systemGray6
        return i
    }()
    
    let scanButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("Search Product", for: .normal)
        b.titleLabel?.font = .systemFont(ofSize: 20, weight: .medium)
        b.tintColor = .white
        b.backgroundColor = .gray
        b.layer.cornerRadius = 20
        return b
    }()
    
    //MARK: - Init
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        backgroundColor = .systemBackground
        setupUI()
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    //MARK: - SetupUI
    
    private func setupUI() {
        [scanImage, scanButton].forEach { addSubview($0) }
        
        scanImage.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.bottom.equalTo(scanButton.snp.top)
        }
        
        scanButton.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(16)
            make.bottom.equalTo(safeAreaLayoutGuide).inset(10)
            make.height.equalTo(60)
            make.width.equalTo(150)
        }
    }
}




