import UIKit
import SnapKit

protocol CartCellDelegate: AnyObject {
    func incrementTapped(in cell: CartCell)
    func decrementTapped(in cell: CartCell)
}

final class CartCell: UITableViewCell {
    
    //MARK: - ID
    
    static let id = "CartCell"
    
    //MARK: - Delegate
    
    weak var delegate: CartCellDelegate?
    
    //MARK: - imageTask
    
    private var imageTask: Task<Void, Never>?
    
    //MARK: - UI
    
    private let productImageLabel: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.layer.cornerRadius = 12
        iv.backgroundColor = .clear
        return iv
    }()
    
    private let titleLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 16, weight: .bold)
        l.textAlignment = .left
        l.numberOfLines = 1
        l.textColor = .black
        return l
    }()
    
    private let priceLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 14)
        l.textColor = .black
        l.numberOfLines = 1
        return l
    }()
    
    private let totalPriceLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 18, weight: .bold)
        l.textAlignment = .right
        l.numberOfLines = 1
        l.textColor = .black
        return l
    }()
    
    private let incrementButton: UIButton = {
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
        return l
    }()
    
    //MARK: - Stacks
    
    private lazy var infoStack: UIStackView = {
        let s = UIStackView(arrangedSubviews: [titleLabel, priceLabel])
        s.axis = .vertical
        s.spacing = 2
        s.alignment = .leading
        return s
    }()
    
    private lazy var buttonStack: UIStackView = {
        let s = UIStackView(arrangedSubviews: [decrementButton, quantityLabel, incrementButton])
        s.axis = .horizontal
        s.spacing = 6
        s.alignment = .center
        return s
    }()
    
    private lazy var centralStack: UIStackView = {
        let s = UIStackView(arrangedSubviews: [infoStack, buttonStack])
        s.axis = .vertical
        s.spacing = 6
        s.alignment = .leading
        return s
    }()
    
    
    //MARK: - Init
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        
        selectionStyle = .none
        setupUI()
        setupActions()
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    //MARK: - Layout
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        contentView.frame = contentView.frame.inset(
            by: UIEdgeInsets(
                top: 6,
                left: 12,
                bottom: 6,
                right: 12))
        contentView.layer.cornerRadius = 12
        contentView.layer.masksToBounds = true
    }
    
    //MARK: - SetupUI
    
    private func setupUI() {
        contentView.backgroundColor = .white
        
        [productImageLabel, centralStack, totalPriceLabel].forEach { contentView.addSubview($0) }
        
        productImageLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().inset(16)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(100)
        }
        
        totalPriceLabel.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(16)
            make.centerY.equalToSuperview()
            make.width.equalTo(80)
        }
        
        centralStack.snp.makeConstraints { make in
            make.leading.equalTo(productImageLabel.snp.trailing).offset(6)
            make.centerY.equalToSuperview()
            make.trailing.equalTo(totalPriceLabel.snp.leading).offset(-8)
        }
                
        [decrementButton, incrementButton].forEach { b in
            b.snp.makeConstraints { make in
                make.height.width.equalTo(30)
            }
        }
    }
    
    //MARK: - Actions
    
    private func setupActions() {
        incrementButton.addTarget(self, action: #selector(incrementTapped), for: .touchUpInside)
        decrementButton.addTarget(self, action: #selector(decrementTapped), for: .touchUpInside)
    }
    
    @objc private func incrementTapped() { delegate?.incrementTapped(in: self) }
    @objc private func decrementTapped() { delegate?.decrementTapped(in: self) }
    
    //MARK: - Configure
    
    func configure(with basket: GroceryBasket) {
        titleLabel.text = basket.product.title
        priceLabel.text = String(format: "%.2f $ / ea", basket.product.price)
        quantityLabel.text = "\(basket.quantity)"
        totalPriceLabel.text = String(format: "%.2f $", basket.totalPrice)
        
        loadImage(filename: basket.product.filename)
    }
    
    //MARK: - LoadImage
    
    private func loadImage(filename: String) {        
        imageTask?.cancel()
        productImageLabel.image = nil
        
        guard !filename.isEmpty else { return }
        
        imageTask = Task {
            do {
                let image = try await ImageLoader.shared.load(filename: filename)
                
                await MainActor.run {
                    self.productImageLabel.image = image
                }
            } catch is CancellationError {
            } catch {
                await MainActor.run {
                    productImageLabel.image = UIImage(named: "placeholder")
                }
            }
        }
    }
    
    //MARK: - Reuse
    
    override func prepareForReuse() {
        super.prepareForReuse()
        
        imageTask?.cancel()
        productImageLabel.image = nil
    }
}


