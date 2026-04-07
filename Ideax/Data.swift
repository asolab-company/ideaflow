import Foundation

enum Data {

    static let applink = URL(string: "https://apps.apple.com/app/id6761769745")!
    static let terms = URL(string: "https://docs.google.com/document/d/e/2PACX-1vT270F8oW3Gt4N_fRbObykgHxk9KDMu2uDlHAe8eMZ7dm34qIfoiaJPcP-acNZzGY3VUDWP8XkWbkl4/pub")!
    static let policy = URL(string: "https://docs.google.com/document/d/e/2PACX-1vT270F8oW3Gt4N_fRbObykgHxk9KDMu2uDlHAe8eMZ7dm34qIfoiaJPcP-acNZzGY3VUDWP8XkWbkl4/pub")!

    static var shareMessage: String {
        """
        Grow your creative mindset!
        \(applink.absoluteString)
        """
    }

    static var shareItems: [Any] { [shareMessage, applink] }
}
