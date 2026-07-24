import UIKit
import SnapKit

final class CartView: UIView {
    
    //MARK: - Table View
    
    let tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .plain)
        tv.separatorStyle = .none
        tv.backgroundColor = .systemGroupedBackground
        tv.rowHeight = 120
        tv.register(CartCell.self, forCellReuseIdentifier: CartCell.id)
        return tv
    }()
    
    let totalPrice: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 24, weight: .bold)
        l.textColor = .black
        l.text = "Total: 0.00 $"
        l.numberOfLines = 1
        return l
    }()
    
    let checkoutButton: UIButton = {
        let b = UIButton()
        b.setTitle("Place an order", for: .normal)
        b.titleLabel?.font = .systemFont(ofSize: 20, weight: .medium)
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
    
    required init?(coder: NSCoder) {fatalError()}
    
    //MARK: - SetupUI
    
    private func setupUI() {
        [tableView, totalPrice, checkoutButton].forEach { addSubview($0) }
        
        checkoutButton.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(16)
            make.bottom.equalTo(safeAreaLayoutGuide).inset(10)
            make.height.equalTo(60)
            make.width.equalTo(150)
        }
        
        totalPrice.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(16)
            make.bottom.equalTo(checkoutButton.snp.top).offset(-5)
        }
        
        tableView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.bottom.equalTo(totalPrice.snp.top)
        }
    }
}
