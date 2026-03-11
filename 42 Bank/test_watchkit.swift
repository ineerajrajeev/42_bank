import WatchKit
class DictationHarness {
    func trigger() {
        WKExtension.shared().visibleInterfaceController?.presentTextInputController(withSuggestions: nil, allowedInputMode: .plain, completion: { _ in })
    }
}
