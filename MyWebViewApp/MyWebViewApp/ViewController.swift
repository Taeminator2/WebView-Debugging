import UIKit

class ViewController: UIViewController {

    private let url = URL(string: "http://localhost:8000")!

    private let openButton: UIButton = {
        let button = UIButton(configuration: .filled())
        button.configuration?.title = "카페 가기"
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "MyWebViewApp"
        view.backgroundColor = .systemBackground

        openButton.addAction(UIAction { [weak self] _ in
            self?.showWebView()
        }, for: .touchUpInside)
        view.addSubview(openButton)
        NSLayoutConstraint.activate([
            openButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            openButton.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])
    }

    private func showWebView() {
        navigationController?.pushViewController(WebViewController(url: url), animated: true)
    }
}
