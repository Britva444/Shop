import UIKit
import RxSwift
import RxCocoa

final class PhotoViewController: UIViewController {
    
    //MARK: - Properties
    
    private let viewModel = PhotoViewModel()
    private let bag = DisposeBag()
    
    //MARK: - RootView
    
    private var rootView: PhotoView {
        view as! PhotoView
    }
    
    //MARK: - Lifecycle
    
    override func loadView() {
        view = PhotoView()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupCamera()
        bindButtons()
        bindViewModel()
    }
}

//MARK: - Private Setup

private extension PhotoViewController {
    
    func setupCamera() {
        viewModel.attachPreview(to: rootView.cameraPreview)
        
        Task {
            await viewModel.startCamera()
        }
    }
    
    func bindButtons() {
        rootView.captureButton.rx.tap
            .subscribe(onNext: { [weak self] in
                self?.viewModel.capturePhoto()
            })
            .disposed(by: bag)
    }
    
    func bindViewModel() {
        viewModel.capturedImage
            .compactMap { $0 }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] image in
                
                guard let self else { return }
                
                let controller = ScanViewController(image: image)
                self.navigationController?
                    .pushViewController(
                        controller,
                        animated: true)
            })
            .disposed(by: bag)
    }
}


