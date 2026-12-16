// Cafezinho — mantém a tela do Mac acordada, como `caffeinate -d`.
// Clique esquerdo no ícone: liga/desliga. Clique direito: menu.

import Cocoa
import IOKit.pwr_mgt

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var assertionID: IOPMAssertionID = 0
    private var isActive = false

    private let menu = NSMenu()
    private let statusLine = NSMenuItem(title: "", action: nil, keyEquivalent: "")
    private let toggleItem = NSMenuItem(title: "", action: #selector(toggle), keyEquivalent: "")

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            button.target = self
            button.action = #selector(handleClick(_:))
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }

        statusLine.isEnabled = false
        toggleItem.target = self
        let quitItem = NSMenuItem(title: "Sair", action: #selector(quit), keyEquivalent: "q")
        quitItem.target = self

        menu.addItem(statusLine)
        menu.addItem(toggleItem)
        menu.addItem(.separator())
        menu.addItem(quitItem)

        updateUI()
    }

    @objc private func handleClick(_ sender: NSStatusBarButton) {
        let event = NSApp.currentEvent
        let wantsMenu = event?.type == .rightMouseUp
            || event?.modifierFlags.contains(.control) == true
        if wantsMenu {
            statusItem.menu = menu
            statusItem.button?.performClick(nil)
            statusItem.menu = nil
        } else {
            toggle()
        }
    }

    @objc private func toggle() {
        isActive ? deactivate() : activate()
        updateUI()
    }

    private func activate() {
        let result = IOPMAssertionCreateWithName(
            kIOPMAssertionTypePreventUserIdleDisplaySleep as CFString,
            IOPMAssertionLevel(kIOPMAssertionLevelOn),
            "Cafezinho mantendo a tela acordada" as CFString,
            &assertionID
        )
        isActive = (result == kIOReturnSuccess)
    }

    private func deactivate() {
        if isActive { IOPMAssertionRelease(assertionID) }
        isActive = false
    }

    private func updateUI() {
        // Ligado: xícara cheia com vapor. Desligado: só o contorno, sem vapor.
        statusItem.button?.image = cupImage(steaming: isActive)
        statusItem.button?.toolTip = isActive ? "Cafezinho: ligado" : "Cafezinho: desligado"

        statusLine.title = isActive ? "Tela sempre acordada" : "Comportamento normal"
        toggleItem.title = isActive ? "Desligar" : "Ligar"
    }

    // Xícara no formato da logo. Ela é igual e fica parada nos dois estados:
    // ligar só enche a xícara e solta o vapor.
    private func cupImage(steaming: Bool) -> NSImage {
        let image = NSImage(size: NSSize(width: 19, height: 17), flipped: false) { _ in
            NSColor.black.set()

            let cup = NSBezierPath()
            cup.move(to: NSPoint(x: 1.8, y: 11.2))
            cup.line(to: NSPoint(x: 13.8, y: 11.2))
            cup.line(to: NSPoint(x: 13.8, y: 6.6))
            cup.curve(to: NSPoint(x: 8.8, y: 1.2),
                      controlPoint1: NSPoint(x: 13.8, y: 3.4), controlPoint2: NSPoint(x: 11.8, y: 1.2))
            cup.line(to: NSPoint(x: 6.8, y: 1.2))
            cup.curve(to: NSPoint(x: 1.8, y: 6.6),
                      controlPoint1: NSPoint(x: 3.8, y: 1.2), controlPoint2: NSPoint(x: 1.8, y: 3.4))
            cup.close()
            cup.lineWidth = 1.6
            cup.lineJoinStyle = .round
            cup.stroke()
            if steaming { cup.fill() }

            let handle = NSBezierPath()
            handle.move(to: NSPoint(x: 13.8, y: 9.6))
            handle.curve(to: NSPoint(x: 13.0, y: 4.4),
                         controlPoint1: NSPoint(x: 18.6, y: 10.2), controlPoint2: NSPoint(x: 18.2, y: 4.2))
            handle.lineWidth = 1.6
            handle.stroke()

            if steaming {
                for x in [4.8, 7.8, 10.8] as [CGFloat] {
                    let steam = NSBezierPath()
                    steam.move(to: NSPoint(x: x, y: 13.5))
                    steam.curve(to: NSPoint(x: x, y: 16.3),
                                controlPoint1: NSPoint(x: x - 1.4, y: 14.5),
                                controlPoint2: NSPoint(x: x + 1.4, y: 15.3))
                    steam.lineWidth = 1.2
                    steam.lineCapStyle = .round
                    steam.stroke()
                }
            }
            return true
        }
        image.isTemplate = true // o macOS pinta de preto ou branco conforme a barra
        image.accessibilityDescription = "Cafezinho"
        return image
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }

    func applicationWillTerminate(_ notification: Notification) {
        deactivate()
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory) // sem ícone no Dock
app.run()
