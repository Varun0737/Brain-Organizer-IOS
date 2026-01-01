import Foundation
import Social
import SwiftUI

// NOTE: This file would normally belong in a separate Share Extension Target in Xcode.
// To implement:
// 1. File > New > Target > Share Extension.
// 2. Setup the Info.plist for activation rules (Text, URL).
// 3. Use this view controller logic.

class ShareViewController: SLComposeServiceViewController {

    override func isContentValid() -> Bool {
        // Do validation of contentText and/or NSExtensionContext attachments here
        return !contentText.isEmpty
    }

    override func didSelectPost() {
        // This is called after the user selects Post. Do the upload of contentText and/or NSExtensionContext attachments.
        
        let text = contentText ?? ""
        
        // In a real app, you would use App Groups (UserDefaults(suiteName: ...)) or a shared Core Data container
        // to save this data so the main app can read it on next launch.
        
        saveToSharedStorage(text: text)
        
        // Inform the host that we're done, so it un-blocks its UI. Note: Alternatively you could call super's -didSelectPost, which will similarly complete the extension context.
        self.extensionContext!.completeRequest(returningItems: [], completionHandler: nil)
    }

    override func configurationItems() -> [Any]! {
        // To add configuration options via table cells at the bottom of the sheet, return an array of SLComposeSheetConfigurationItem here.
        return []
    }
    
    private func saveToSharedStorage(text: String) {
        // Stub implementation
        // let defaults = UserDefaults(suiteName: "group.com.yourapp.brainos")
        // var incoming = defaults?.array(forKey: "incomingCaptures") as? [String] ?? []
        // incoming.append(text)
        // defaults?.set(incoming, forKey: "incomingCaptures")
    }
}
