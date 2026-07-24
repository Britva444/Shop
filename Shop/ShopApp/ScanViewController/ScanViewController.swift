import UIKit
import RxSwift
import RxCocoa

final class ScanViewController: UIViewController {
    
    //MARK: - Properties
    private let viewModel: ScanViewModel
    private let bag = DisposeBag()
    
    //MARK: - RootView
    private var rootView: ScanView {
        view as! ScanView
    }
    
    //MARK: - Init
    
    init(image: UIImage) {
        self.viewModel = ScanViewModel(image: image)
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    //MARK: - Lifecycle
    override func loadView() {
        view = ScanView()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        bindViewModel()
    }
}

private extension ScanViewController {
    
    func bindViewModel() {
        viewModel.image
            .compactMap { $0 }
            .observe(on: MainScheduler.instance)
            .bind(to: rootView.scanImage.rx.image)
            .disposed(by: bag)
    }
}

