import SwiftUI
import UIKit
import UniformTypeIdentifiers

final class KeyboardViewController: UIInputViewController {
    private var model: KeyboardControllerModel!
    private var hostingController: UIHostingController<KeyboardRootView>?
    private var heightConstraint: NSLayoutConstraint?

    override func viewDidLoad() {
        super.viewDidLoad()

        let store = StickerStore()
        model = KeyboardControllerModel(store: store)
        wireCallbacks()

        let rootView = KeyboardRootView(model: model)
        let host = UIHostingController(rootView: rootView)
        host.view.backgroundColor = .clear
        host.view.translatesAutoresizingMaskIntoConstraints = false

        addChild(host)
        view.addSubview(host.view)
        host.didMove(toParent: self)

        NSLayoutConstraint.activate([
            host.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            host.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            host.view.topAnchor.constraint(equalTo: view.topAnchor),
            host.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        let constraint = view.heightAnchor.constraint(equalToConstant: 278)
        constraint.priority = UILayoutPriority(999)
        constraint.isActive = true
        heightConstraint = constraint

        hostingController = host
        syncContext()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        model.store.reloadFromDisk()
        syncContext()
    }

    override func textDidChange(_ textInput: UITextInput?) {
        super.textDidChange(textInput)
        syncContext()
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        syncContext()
    }

    private func wireCallbacks() {
        model.onInsertText = { [weak self] text in
            self?.textDocumentProxy.insertText(text)
        }

        model.onDeleteBackward = { [weak self] count in
            guard let proxy = self?.textDocumentProxy else { return }
            for _ in 0..<count {
                proxy.deleteBackward()
            }
        }

        model.onAdvanceInputMode = { [weak self] in
            self?.advanceToNextInputMode()
        }

        model.onCopyStickerPNG = { [weak self] pngData in
            guard self?.hasFullAccess == true else { return false }
            UIPasteboard.general.setData(pngData, forPasteboardType: UTType.png.identifier)
            return true
        }
    }

    private func syncContext() {
        let isDark: Bool
        switch textDocumentProxy.keyboardAppearance {
        case .dark:
            isDark = true
        case .light:
            isDark = false
        default:
            isDark = traitCollection.userInterfaceStyle == .dark
        }

        model.syncDocumentContext(
            textDocumentProxy.documentContextBeforeInput,
            hasFullAccess: hasFullAccess,
            needsGlobe: needsInputModeSwitchKey,
            isDark: isDark
        )
    }
}
