import UIKit
import RxSwift
import RxCocoa

final class CartViewController: UIViewController {
    
    //MARK: - Properties
    
    private let viewModel = CartViewModel()
    private let bag = DisposeBag()
    
    private var items: [GroceryBasket] = []
    
    //MARK: - RootView
    
    private var rootView: CartView {
        view as! CartView
    }
    
    override func loadView() {
        view = CartView()
    }
    
    //MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupNavigation()
        setupTableView()
        bindViewModel()
        viewModel.reloadItems()
    }
    
    //MARK: - Navigation
    
    private func setupNavigation() {
        title = "Cart"
        
        let apperance = UINavigationBarAppearance()
        apperance.backgroundColor = .white
        apperance.titleTextAttributes = [.font: UIFont.systemFont(ofSize: 25, weight: .medium),
                                         .foregroundColor: UIColor.black
        ]
        
        navigationController?.navigationBar.standardAppearance = apperance
        navigationController?.navigationBar.scrollEdgeAppearance = apperance
    }
    
    //MARK: - SetupTableView
    
    private func setupTableView() {
        rootView.tableView.dataSource = self
        rootView.tableView.delegate = self
    }
    
    //MARK: - Binding
    
    private func bindViewModel() {
        viewModel.cartItems
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] baskets in
                guard let self else { return }
                self.items = baskets
                self.rootView.tableView.reloadData()
            })
            .disposed(by: bag)
        
        viewModel.totalPrice
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] total in
                self?.rootView.totalPrice.text = String(format: "Total: %.2f $", total)
                
            })
            .disposed(by: bag)
    }
}

//MARK: - UITableViewDataSource

extension CartViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        items.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: CartCell.id, for: indexPath) as? CartCell else { return UITableViewCell() }
        
        cell.configure(with: items[indexPath.row])
        cell.delegate = self
        return cell
    }
}

//MARK: - UITableViewDelegate

extension CartViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        
        let deleteAction = UIContextualAction(
            style: .destructive,
            title: "Delete"
        ) { [weak self] _, _, completion in
            guard let self else { return }
            self.viewModel.remove(self.items[indexPath.row].product)
            completion(true)
        }
        
        deleteAction.image = UIImage(systemName: "trash")
        return UISwipeActionsConfiguration(actions: [deleteAction])
    }
}

//MARK: - CartCellDelegate

extension CartViewController: CartCellDelegate {
    func incrementTapped(in cell: CartCell) {
        guard let indexPath = rootView.tableView.indexPath(for: cell) else { return }
        viewModel.addToCart(items[indexPath.row].product)
    }
    
    func decrementTapped(in cell: CartCell) {
        guard let indexPath = rootView.tableView.indexPath(for: cell) else { return }
        viewModel.decrementFromCart(items[indexPath.row].product)
    }
}
