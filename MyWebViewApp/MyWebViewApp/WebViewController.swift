import UIKit
import WebKit

class WebViewController: UIViewController {

    private let url: URL
    private var webView: WKWebView!

    init(url: URL) {
        self.url = url
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            primaryAction: UIAction(title: "멤버십 적용") { [weak self] _ in
                self?.applyMembership()
            }
        )

        let configuration = WKWebViewConfiguration()
        configuration.applicationNameForUserAgent = "MyCafeApp"
        configuration.userContentController.add(self, name: "order")
        configuration.userContentController.addUserScript(WKUserScript(
            source: "window.appInfo = { userName: '홍길동' };",
            injectionTime: .atDocumentStart,
            forMainFrameOnly: true
        ))

        webView = WKWebView(frame: .zero, configuration: configuration)
        #if DEBUG
        webView.isInspectable = true
        #endif
        webView.navigationDelegate = self
        webView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(webView)
        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            webView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            webView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
        ])

        let cookie = HTTPCookie(properties: [
            .originURL: url,
            .path: "/",
            .name: "session",
            .value: "demo-token",
        ])!
        webView.configuration.websiteDataStore.httpCookieStore.setCookie(cookie) {
            self.webView.load(URLRequest(url: self.url))
        }
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        if isMovingFromParent {
            webView.configuration.userContentController.removeAllScriptMessageHandlers()
        }
    }

    // Swift → JS
    private func applyMembership() {
        webView.evaluateJavaScript("applyMembership(0.1)")
    }
}

extension WebViewController: WKNavigationDelegate {
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        title = webView.title
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        let message = """
            \(error.localizedDescription)

            터미널에서 로컬 서버를 실행한 뒤 다시 시도하세요.
            python3 MyCafeWeb/server.py
            """
        let alert = UIAlertController(title: "페이지를 열 수 없습니다", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "확인", style: .default))
        present(alert, animated: true)
    }
}

// JS → Swift
extension WebViewController: WKScriptMessageHandler {
    func userContentController(
        _ userContentController: WKUserContentController,
        didReceive message: WKScriptMessage
    ) {
        guard let body = message.body as? [String: Any],
              let total = body["total"] as? Int else { return }

        let alert = UIAlertController(title: "주문 완료", message: "\(total.formatted())원 결제되었습니다.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "확인", style: .default))
        present(alert, animated: true)
    }
}
