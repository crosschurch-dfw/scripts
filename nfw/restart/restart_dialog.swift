import Cocoa

let BUILD = "1.5"

let args = CommandLine.arguments
let appName   = args.count > 1 ? args[1] : "the app"
let campus    = args.count > 2 ? args[2] : ""
let prevDelay = args.count > 3 ? args[3] : ""
let resultFile = args.count > 4 ? args[4] : ""

let BG    = NSColor(srgbRed: 242/255, green: 241/255, blue: 232/255, alpha: 1)
let TEAL  = NSColor(srgbRed:  72/255, green: 128/255, blue: 147/255, alpha: 1)
let TEXT  = NSColor(srgbRed:  28/255, green:  28/255, blue:  28/255, alpha: 1)
let MUTED = NSColor(srgbRed: 122/255, green: 122/255, blue: 114/255, alpha: 1)
let BTNBG = NSColor(srgbRed: 222/255, green: 218/255, blue: 208/255, alpha: 1)
let WARN  = NSColor(srgbRed: 224/255, green: 237/255, blue: 241/255, alpha: 1)
let WTEXT = NSColor(srgbRed:  47/255, green: 104/255, blue: 120/255, alpha: 1)
let RED   = NSColor(srgbRed: 192/255, green:  57/255, blue:  43/255, alpha: 1)
let ORG   = NSColor(srgbRed: 196/255, green: 124/255, blue:   0/255, alpha: 1)
let CAMPUSCLR = NSColor(srgbRed: 138/255, green: 158/255, blue: 168/255, alpha: 1)

class ColorBox: NSView {
    var color: NSColor { didSet { layer?.backgroundColor = color.cgColor } }
    init(_ c: NSColor) { color = c; super.init(frame: .zero); wantsLayer = true; layer?.backgroundColor = c.cgColor }
    required init?(coder: NSCoder) { fatalError() }
}

func label(_ text: String, size: CGFloat, weight: NSFont.Weight = .regular, color: NSColor = .labelColor) -> NSTextField {
    let f = NSTextField(labelWithString: text)
    f.font = NSFont.systemFont(ofSize: size, weight: weight)
    f.textColor = color
    f.isSelectable = false
    f.alignment = .center
    return f
}

func btn(_ title: String, bg: NSColor, fg: NSColor) -> NSButton {
    let b = NSButton(title: title, target: nil, action: nil)
    b.wantsLayer = true; b.isBordered = false; b.bezelStyle = .rounded
    b.font = NSFont.systemFont(ofSize: 12, weight: .bold)
    b.layer?.backgroundColor = bg.cgColor; b.layer?.cornerRadius = 6
    b.contentTintColor = fg
    b.translatesAutoresizingMaskIntoConstraints = false
    b.heightAnchor.constraint(equalToConstant: 30).isActive = true
    return b
}

class DialogController: NSObject, NSApplicationDelegate {
    var window: NSWindow!
    var countdown: NSTextField!
    var secs = 120
    var timer: Timer?

    func applicationDidFinishLaunching(_ n: Notification) {
        NSApp.activate(ignoringOtherApps: true)

        let hasBanner = !prevDelay.isEmpty
        let h: CGFloat = hasBanner ? 378 : 352
        window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 460, height: h),
                          styleMask: [.titled], backing: .buffered, defer: false)
        window.title = "Scheduled Restart"
        window.level = .floating
        window.backgroundColor = BG
        window.isReleasedWhenClosed = false

        let cv = window.contentView!
        var stack: [NSView] = []

        // Teal accent bar
        let bar = ColorBox(TEAL)
        bar.translatesAutoresizingMaskIntoConstraints = false
        cv.addSubview(bar)
        pin(bar, to: cv, top: 0, h: 5)

        // Previously delayed banner
        if hasBanner {
            let banner = ColorBox(WARN)
            banner.translatesAutoresizingMaskIntoConstraints = false
            cv.addSubview(banner)
            pin(banner, to: cv, below: bar, h: 32)
            let bl = label("Previously delayed: \(prevDelay)", size: 11, weight: .bold, color: WTEXT)
            bl.alignment = .left
            bl.translatesAutoresizingMaskIntoConstraints = false
            banner.addSubview(bl)
            NSLayoutConstraint.activate([bl.centerYAnchor.constraint(equalTo: banner.centerYAnchor),
                                         bl.leadingAnchor.constraint(equalTo: banner.leadingAnchor, constant: 24)])
            stack.append(banner)
        } else {
            stack.append(bar)
        }

        // Logo — bundled at Contents/Resources/cc_logo.png
        var logoBottom: NSView = stack.last!
        var logoPad: CGFloat = 14
        if let logoPath = Bundle.main.path(forResource: "cc_logo", ofType: "png"),
           let logoImage = NSImage(contentsOfFile: logoPath) {
            let lv = NSImageView(image: logoImage)
            lv.imageScaling = .scaleProportionallyUpOrDown
            lv.translatesAutoresizingMaskIntoConstraints = false
            cv.addSubview(lv)
            let aspect = logoImage.size.width / max(logoImage.size.height, 1)
            NSLayoutConstraint.activate([
                lv.topAnchor.constraint(equalTo: stack.last!.bottomAnchor, constant: 16),
                lv.leadingAnchor.constraint(equalTo: cv.leadingAnchor, constant: 24),
                lv.heightAnchor.constraint(equalToConstant: 28),
                lv.widthAnchor.constraint(equalToConstant: 28 * aspect)
            ])
            logoBottom = lv
            logoPad = 4
        }

        // Campus label
        let campusLbl = label(campus.uppercased(), size: 9, weight: .bold, color: CAMPUSCLR)
        campusLbl.alignment = .left
        campusLbl.translatesAutoresizingMaskIntoConstraints = false
        cv.addSubview(campusLbl)
        NSLayoutConstraint.activate([campusLbl.topAnchor.constraint(equalTo: logoBottom.bottomAnchor, constant: logoPad),
                                      campusLbl.leadingAnchor.constraint(equalTo: cv.leadingAnchor, constant: 24)])

        // Divider
        let div = ColorBox(BTNBG)
        div.translatesAutoresizingMaskIntoConstraints = false
        cv.addSubview(div)
        NSLayoutConstraint.activate([div.topAnchor.constraint(equalTo: campusLbl.bottomAnchor, constant: 8),
                                      div.leadingAnchor.constraint(equalTo: cv.leadingAnchor, constant: 24),
                                      div.trailingAnchor.constraint(equalTo: cv.trailingAnchor, constant: -24),
                                      div.heightAnchor.constraint(equalToConstant: 1)])

        // Title
        let titleLbl = label("SCHEDULED RESTART", size: 10, weight: .bold, color: TEAL)
        titleLbl.translatesAutoresizingMaskIntoConstraints = false
        cv.addSubview(titleLbl)
        NSLayoutConstraint.activate([titleLbl.topAnchor.constraint(equalTo: div.bottomAnchor, constant: 14),
                                      titleLbl.centerXAnchor.constraint(equalTo: cv.centerXAnchor)])

        // Body
        let body = label("\(appName) will be force-quit.\nSave your work now. Restarting automatically\nif no action is taken.",
                         size: 11, color: MUTED)
        body.translatesAutoresizingMaskIntoConstraints = false
        cv.addSubview(body)
        NSLayoutConstraint.activate([body.topAnchor.constraint(equalTo: titleLbl.bottomAnchor, constant: 8),
                                      body.centerXAnchor.constraint(equalTo: cv.centerXAnchor)])

        // TIME REMAINING label
        let timeLbl = label("TIME REMAINING", size: 8, weight: .bold,
                            color: NSColor(srgbRed: 170/255, green: 168/255, blue: 158/255, alpha: 1))
        timeLbl.translatesAutoresizingMaskIntoConstraints = false
        cv.addSubview(timeLbl)
        NSLayoutConstraint.activate([timeLbl.topAnchor.constraint(equalTo: body.bottomAnchor, constant: 12),
                                      timeLbl.centerXAnchor.constraint(equalTo: cv.centerXAnchor)])

        // Countdown number
        countdown = label("2:00", size: 48, weight: .bold, color: TEXT)
        countdown.translatesAutoresizingMaskIntoConstraints = false
        cv.addSubview(countdown)
        NSLayoutConstraint.activate([countdown.topAnchor.constraint(equalTo: timeLbl.bottomAnchor, constant: 2),
                                      countdown.centerXAnchor.constraint(equalTo: cv.centerXAnchor)])

        // Buttons
        let b10   = btn("Delay 10 min",  bg: BTNBG, fg: TEXT)
        let b1hr  = btn("Delay 1 hr",    bg: BTNBG, fg: TEXT)
        let bCxl  = btn("Cancel  ⌘⇧~",  bg: BTNBG, fg: MUTED)
        let bNow  = btn("Restart Now",   bg: TEAL,  fg: .white)
        b10.target  = self; b10.action  = #selector(delay10)
        b1hr.target = self; b1hr.action = #selector(delay1hr)
        bCxl.target = self; bCxl.action = #selector(cancelRestart)
        bNow.target = self; bNow.action = #selector(restartNow)
        // Global abort shortcut: Cmd+Shift+~ (tilde key)
        bCxl.keyEquivalent = "~"
        bCxl.keyEquivalentModifierMask = [.command]

        let spacer = NSView(); spacer.translatesAutoresizingMaskIntoConstraints = false
        let btnRow = NSStackView(views: [b10, b1hr, spacer, bCxl, bNow])
        btnRow.orientation = .horizontal; btnRow.spacing = 10
        btnRow.translatesAutoresizingMaskIntoConstraints = false
        cv.addSubview(btnRow)
        NSLayoutConstraint.activate([btnRow.topAnchor.constraint(equalTo: countdown.bottomAnchor, constant: 16),
                                      btnRow.leadingAnchor.constraint(equalTo: cv.leadingAnchor, constant: 24),
                                      btnRow.trailingAnchor.constraint(equalTo: cv.trailingAnchor, constant: -24)])

        // Build label
        let buildLbl = label("build \(BUILD)", size: 9, color: NSColor(srgbRed: 190/255, green: 188/255, blue: 178/255, alpha: 1))
        buildLbl.alignment = .right
        buildLbl.translatesAutoresizingMaskIntoConstraints = false
        cv.addSubview(buildLbl)
        NSLayoutConstraint.activate([
            buildLbl.topAnchor.constraint(equalTo: btnRow.bottomAnchor, constant: 10),
            buildLbl.trailingAnchor.constraint(equalTo: cv.trailingAnchor, constant: -24)
        ])

        window.center(); window.makeKeyAndOrderFront(nil)

        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.secs -= 1
            let m = self.secs / 60, s = self.secs % 60
            self.countdown.stringValue = String(format: "%d:%02d", m, s)
            self.countdown.textColor = self.secs <= 10 ? RED : self.secs <= 30 ? ORG : TEXT
            if self.secs <= 0 { self.finish(0) }
        }
    }

    func finish(_ code: Int32) {
        timer?.invalidate()
        // Write result to file (read by polling AppleScript) instead of stdout
        if !resultFile.isEmpty {
            try? "\(code)".write(toFile: resultFile, atomically: true, encoding: .utf8)
        }
        NSApp.terminate(nil)
    }

    @objc func delay10()       { finish(1) }
    @objc func delay1hr()      { finish(2) }
    @objc func cancelRestart() { finish(3) }
    @objc func restartNow()    { finish(0) }
}

func pin(_ v: NSView, to cv: NSView, top: CGFloat? = nil, below: NSView? = nil, h: CGFloat) {
    if let t = top {
        NSLayoutConstraint.activate([v.topAnchor.constraint(equalTo: cv.topAnchor, constant: t)])
    } else if let b = below {
        NSLayoutConstraint.activate([v.topAnchor.constraint(equalTo: b.bottomAnchor)])
    }
    NSLayoutConstraint.activate([v.leadingAnchor.constraint(equalTo: cv.leadingAnchor),
                                   v.trailingAnchor.constraint(equalTo: cv.trailingAnchor),
                                   v.heightAnchor.constraint(equalToConstant: h)])
}

let delegate = DialogController()
let app = NSApplication.shared
app.setActivationPolicy(.regular)
app.delegate = delegate
app.run()
