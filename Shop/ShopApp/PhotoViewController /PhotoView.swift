import UIKit
import SnapKit

final class PhotoView: UIView {
    
    let cameraPreview = CameraPreviewView()
    
    let captureButton: UIButton = {
        let b = UIButton(type: .system)
        b.setImage(UIImage(systemName: "camera.circle.fill"), for: .normal)
        b.tintColor = .white
        b.backgroundColor = .gray
        b.layer.cornerRadius = 35
        return b
    }()
    
    //MARK: - Init
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        backgroundColor = .black
        setupUI()
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    private func setupUI() {
        [cameraPreview, captureButton].forEach { addSubview($0) }
        
        cameraPreview.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        captureButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.bottom.equalTo(safeAreaLayoutGuide).inset(30)
            make.width.height.equalTo(70)
        }
    }
}
