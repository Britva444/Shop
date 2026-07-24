import UIKit
import SnapKit
import RxSwift
import RxCocoa

final class ProductCell: UICollectionViewCell {
    
    //MARK: - ID
    
    static let id = "ProductCell"
    
    //MARK: - Properties
    
    let addTapped = PublishRelay<Void>()
    let decrementTapped = PublishRelay<Void>()
    
    var bag = DisposeBag()
    
    private var imageTask: Task<Void, Never>?
    
    //MARK: - UI
    
    private let productImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.layer.cornerRadius = 12
        iv.backgroundColor = .clear
        return iv
    }()
    
    private let titleLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 14, weight: .semibold)
        l.textAlignment = .left
        l.numberOfLines = 1
        l.textColor = .black
        return l
    }()
    
    private let priceLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 15, weight: .medium)
        l.textColor = .gray
        l.numberOfLines = 1
        return l
    }()
    
    private let addButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("+", for: .normal)
        b.titleLabel?.font = .systemFont(ofSize: 20, weight: .medium)
        b.contentHorizontalAlignment = .center
        b.contentVerticalAlignment = .center
        b.tintColor = .white
        b.backgroundColor = .gray
        b.layer.cornerRadius = 14
        return b
    }()
    
    private let decrementButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("-", for: .normal)
        b.titleLabel?.font = .systemFont(ofSize: 20, weight: .medium)
        b.contentHorizontalAlignment = .center
        b.contentVerticalAlignment = .center
        b.tintColor = .white
        b.backgroundColor = .gray
        b.layer.cornerRadius = 14
        return b
    }()
    
    private let quantityLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 15, weight: .bold)
        l.numberOfLines = 1
        l.textColor = .black
        l.textAlignment = .center
        l.text = "0"
        return l
    }()
    
    private lazy var stack: UIStackView = {
        let s = UIStackView(arrangedSubviews: [decrementButton, quantityLabel, addButton])
        s.axis = .horizontal
        s.distribution = .equalSpacing
        s.alignment = .center
        return s
    }()
    
    //MARK: - Init
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        setupUI()
        bindButtons()
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    //MARK: - SetupUI
    
    private func setupUI() {
        contentView.backgroundColor = .white
        contentView.layer.cornerRadius = 18
        [productImageView, titleLabel, priceLabel, stack].forEach { contentView.addSubview($0) }
        
        productImageView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(12)
            make.height.equalTo(140)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(productImageView.snp.bottom).offset(5)
            make.leading.trailing.equalToSuperview().inset(12)
        }
        
        priceLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(5)
            make.leading.trailing.equalToSuperview().inset(12)
        }
        
        stack.snp.makeConstraints { make in
            make.top.equalTo(priceLabel.snp.bottom).offset(5)
            make.leading.trailing.equalToSuperview().inset(12)
            make.bottom.equalToSuperview().inset(12)
        }
        
        [decrementButton, addButton].forEach { b in
            b.snp.makeConstraints { make in
                make.height.width.equalTo(30)
            }
        }
    }
    
    //MARK: - RxBindButtons
    
    private func bindButtons() {
        addButton.rx.tap
            .bind(to: addTapped)
            .disposed(by: bag)
        
        decrementButton.rx.tap
            .bind(to: decrementTapped)
            .disposed(by: bag)
    }
    
    //MARK: - Configure
    
    func configure(with product: Product, quantity: Int) {
        titleLabel.text = product.title
        priceLabel.text = String(format: "%.2f $", product.price)
        quantityLabel.text = "\(quantity)"
        
        decrementButton.alpha = quantity > 0 ? 1.0 : 0.0
        decrementButton.isEnabled = quantity > 0
        
        loadImage(filename: product.filename)
    }
    
    //MARK: - LoadImage
    
    private func loadImage(filename: String)  {
        imageTask?.cancel()
        productImageView.image = nil
        
        imageTask = Task {
            do {
                let image = try await ImageLoader.shared.load(filename: filename)
                try Task.checkCancellation()
                
                await MainActor.run {
                    self.productImageView.image = image
                }
            } catch is CancellationError {
            } catch {
                productImageView.image = UIImage(named: "placeholder")
            }
        }
    }
    
    //MARK: - Reuse
    
    override func prepareForReuse() {
        super.prepareForReuse()
        
        imageTask?.cancel()
        productImageView.image = nil
        quantityLabel.text = "0"
        
        bag = DisposeBag()
        bindButtons()
    }
}


