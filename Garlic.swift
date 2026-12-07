import SwiftUI
import WebKit
import UIKit

@main struct GarlicApp: App {
    var body: some Scene { WindowGroup { Home() } }
}

final class Browser: NSObject, ObservableObject, WKNavigationDelegate, WKDownloadDelegate {
    let web = WKWebView()
    @Published var status = "غير متصل"
    @Published var error: String? = nil
    @Published var exportURL: URL? = nil
    override init() { super.init(); web.navigationDelegate = self; web.allowsBackForwardNavigationGestures = true }
    func connect(_ input: String) {
        let host = input.trimmingCharacters(in: .whitespacesAndNewlines)
        let parts = host.split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count == 4, parts.allSatisfy({ UInt8($0) != nil }), let url = URL(string: "http://\(host):8082") else { error = "أدخل عنوان IPv4 صحيحاً"; return }
        error = nil; status = "جاري الاتصال"; web.load(URLRequest(url: url, timeoutInterval: 20))
    }
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) { status = "متصل" }
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError e: Error) { status = "غير متصل"; error = e.localizedDescription }
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError e: Error) { status = "غير متصل"; error = e.localizedDescription }
    func webView(_ webView: WKWebView, decidePolicyFor response: WKNavigationResponse, decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void) {
        let attachment = (response.response as? HTTPURLResponse)?.value(forHTTPHeaderField: "Content-Disposition")?.lowercased().contains("attachment") ?? false
        decisionHandler(!response.canShowMIMEType || attachment ? .download : .allow)
    }
    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) { decisionHandler(action.shouldPerformDownload ? .download : .allow) }
    func webView(_ webView: WKWebView, navigationAction: WKNavigationAction, didBecome download: WKDownload) { download.delegate = self }
    func webView(_ webView: WKWebView, navigationResponse: WKNavigationResponse, didBecome download: WKDownload) { download.delegate = self }
    private var destinations: [ObjectIdentifier: URL] = [:]
    func download(_ download: WKDownload, decideDestinationUsing response: URLResponse, suggestedFilename: String, completionHandler: @escaping (URL?) -> Void) {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        do { try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true); let url = dir.appendingPathComponent((suggestedFilename as NSString).lastPathComponent); destinations[ObjectIdentifier(download)] = url; completionHandler(url) } catch { self.error = error.localizedDescription; completionHandler(nil) }
    }
    func downloadDidFinish(_ download: WKDownload) { exportURL = destinations.removeValue(forKey: ObjectIdentifier(download)) }
    func download(_ download: WKDownload, didFailWithError e: Error, resumeData: Data?) { destinations.removeValue(forKey: ObjectIdentifier(download)); error = e.localizedDescription }
}
struct WebPanel: UIViewRepresentable {
    let web: WKWebView
    func makeUIView(context: Context) -> WKWebView { web }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
struct Share: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> UIActivityViewController { UIActivityViewController(activityItems: [url], applicationActivities: nil) }
    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}
struct Home: View {
    @AppStorage("ps5IP") var ip = ""
    @StateObject private var browser = Browser()
    @State private var showShare = false
    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 10) {
                HStack { Label("Garlic SaveMgr", systemImage: "gamecontroller.fill").font(.headline); Spacer(); Text(browser.status).font(.caption).foregroundStyle(.secondary) }
                HStack { TextField("192.168.1.10", text: $ip).keyboardType(.decimalPad).textFieldStyle(.roundedBorder).autocorrectionDisabled(); Button("اتصال") { browser.connect(ip); UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil) }.buttonStyle(.borderedProminent) }
                HStack { Button { browser.web.goBack() } label: { Image(systemName: "chevron.backward") }; Spacer(); Button { browser.web.goForward() } label: { Image(systemName: "chevron.forward") }; Spacer(); Button { browser.web.reload() } label: { Image(systemName: "arrow.clockwise") }; Spacer(); Button { browser.connect(ip) } label: { Image(systemName: "house") } }.padding(.horizontal, 10)
                if let error = browser.error { Text(error).font(.caption).foregroundStyle(.red) }
            }.padding().background(.regularMaterial)
            WebPanel(web: browser.web)
        }.onChange(of: browser.exportURL) { value in showShare = value != nil }.sheet(isPresented: $showShare, onDismiss: { browser.exportURL = nil }) { if let url = browser.exportURL { Share(url: url) } }
    }
}
