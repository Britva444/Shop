import UIKit
import RxSwift
import RxCocoa

final class ProductsViewController: UIViewController {
    
    //MARK: - Properties
    
    private let viewModel = ProductsViewModel()
    private let bag = DisposeBag()
    
    private var products: [Product] = []
    private var activeFilter: FilterType?
    
    //MARK: - RootView
    
    private var rootView: ProductsView {
        view as! ProductsView
    }
    
    //MARK: - Lifecycle
    
    override func loadView() {
        view = ProductsView()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupNavigation()
        buttonTransition()
        setupCollections()
        bindViewModel()
        viewModel.loadProducts()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        viewModel.refreshCartCount()
        rootView.productsCollectionView.reloadData()
    }
    
    //MARK: - Navigation
    
    private func setupNavigation() {
        title = "Shop"
        
        let apperance = UINavigationBarAppearance()
        apperance.backgroundColor = .white
        apperance.titleTextAttributes = [
            .font: UIFont.systemFont(ofSize: 25, weight: .medium),
            .foregroundColor: UIColor.black
        ]
        
        navigationController?.navigationBar.standardAppearance = apperance
        navigationController?.navigationBar.scrollEdgeAppearance = apperance
    }
    
    private func buttonTransition() { ///Лучше создать отдельный класс роутер для перехода
        rootView.cartButton.rx.tap
            .subscribe(onNext: { [weak self] in
                self?.openCart()
            })
            .disposed(by: bag)
        
        rootView.searchButton.rx.tap
            .subscribe(onNext: { [weak self] in
                self?.openPhoto()
            })
            .disposed(by: bag)
    }
    
    //MARK: - Collection delegate/dataSource
    
    private func setupCollections() {
        rootView.filterProductsCollectionView.dataSource = self
        rootView.filterProductsCollectionView.delegate = self
        rootView.productsCollectionView.dataSource = self
        rootView.productsCollectionView.delegate = self
    }
    
    //MARK: - Binding
    
    private func bindViewModel() {
        
        viewModel.filteredProduct
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] products in
                guard let self else { return }
                self.products = products
                self.rootView.productsCollectionView.reloadData()
            })
            .disposed(by: bag)
        
        viewModel.cartCount
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] count in
                self?.rootView.updateBadge(count: count)
            })
            .disposed(by: bag)
        
        viewModel.selectedFilter
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] filter in
                self?.activeFilter = filter
                self?.rootView.filterProductsCollectionView.reloadData()
            })
            .disposed(by: bag)
    }
    
    //MARK: - BindTappedCell
    
    private func bindCell(_ cell: ProductCell, at indexPath: IndexPath) {
        let product = products[indexPath.item]
        
        cell.addTapped
            .subscribe(onNext: { [weak self] in
                guard let self else { return }
                self.viewModel.addToCart(product)
                self.rootView.productsCollectionView.reloadItems(at: [indexPath])
            })
            .disposed(by: cell.bag)
        
        cell.decrementTapped
            .subscribe(onNext: { [weak self] in
                guard let self else { return }
                self.viewModel.decrementFromCart(product)
                self.rootView.productsCollectionView.reloadItems(at: [indexPath])
            })
            .disposed(by: cell.bag)
    }
    
    //MARK: - Transition
    
    ///Можно сделать общий метод или создать перечисление
    private func openCart() {
        navigationController?.pushViewController(CartViewController(), animated: true)
    }
    
    private func openPhoto() {
        navigationController?.pushViewController(PhotoViewController(), animated: true)
    }
    
}

//MARK: - CollectionDataSource

extension ProductsViewController: UICollectionViewDataSource {
    
    func collectionView(_ collectionView: UICollectionView,numberOfItemsInSection section: Int) -> Int {
        collectionView === rootView.filterProductsCollectionView ? FilterType.allCases.count : products.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if collectionView === rootView.filterProductsCollectionView {
            guard let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: FilterCell.id,
                for: indexPath) as? FilterCell else { return UICollectionViewCell() }
            
            cell.configure(
                filter: FilterType.allCases[indexPath.item],
                isActive: activeFilter == FilterType.allCases[indexPath.item])
            return cell
        }
        
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: ProductCell.id,
            for: indexPath) as? ProductCell else { return UICollectionViewCell()  }
        let product = products[indexPath.item]
        cell.configure(with: product, quantity: viewModel.quantityInCart(for: product))
        
        bindCell(cell, at: indexPath)
        
        return cell
    }
}

//MARK: - CollectionViewDelegate

extension ProductsViewController: UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView,
                        didSelectItemAt indexPath: IndexPath) {
        guard collectionView === rootView.filterProductsCollectionView else { return }
        self.viewModel.toggleFilter(FilterType.allCases[indexPath.item])
    }
}

//MARK: - CollectionFlowLayout

extension ProductsViewController: UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        if collectionView === rootView.filterProductsCollectionView {
            return CGSize(width: 120, height: 40)
        }
        
        let insets = collectionView.contentInset
        
        let totalWidth = collectionView.bounds.width - insets.left - insets.right - 12
        let itemWidth = totalWidth / 2
        return CGSize(width: itemWidth, height: 240)
    }
}



