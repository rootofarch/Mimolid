import AppKit
import ServiceManagement

// Looks up a string in the system language; falls back to English (CFBundleDevelopmentRegion)
func L(_ key: String, _ args: CVarArg...) -> String {
    let format = NSLocalizedString(key, comment: "")
    return args.isEmpty ? format : String(format: format, locale: Locale.current, arguments: args)
}

@discardableResult
func run(_ path: String, _ args: [String]) -> (status: Int32, output: String) {
    let process = Process()
    let pipe = Pipe()
    process.executableURL = URL(fileURLWithPath: path)
    process.arguments = args
    process.standardInput = FileHandle.nullDevice
    process.standardOutput = pipe
    process.standardError = FileHandle.nullDevice
    do { try process.run() } catch { return (-1, "") }
    let data = pipe.fileHandleForReading.readDataToEndOfFile()
    process.waitUntilExit()
    return (process.terminationStatus, String(data: data, encoding: .utf8) ?? "")
}

func setSleepDisabled(_ on: Bool) -> Bool {
    return run("/usr/bin/sudo", ["-n", "/usr/bin/pmset", "-a", "disablesleep", on ? "1" : "0"]).status == 0
}

// True when the user has enabled Touch ID for sudo
func sudoSupportsTouchID() -> Bool {
    return ["/etc/pam.d/sudo_local", "/etc/pam.d/sudo"].contains { path in
        guard let text = try? String(contentsOfFile: path, encoding: .utf8) else { return false }
        return text.split(separator: "\n").contains { line in
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            return !trimmed.hasPrefix("#") && trimmed.contains("pam_tid.so")
        }
    }
}

// Installs a rule that allows exactly two pmset commands without a password.
// Uses Touch ID through sudo when available, otherwise the macOS administrator prompt.
func requestPermission() -> Bool {
    let uid = getuid()
    let rule = "#\(uid) ALL=(root) NOPASSWD: /usr/bin/pmset -a disablesleep 1, /usr/bin/pmset -a disablesleep 0"
    let shell = "set -e; f=$(mktemp); echo '\(rule)' > \"$f\"; /usr/sbin/visudo -cf \"$f\"; "
        + "mkdir -p /etc/sudoers.d; install -m 0440 -o root -g wheel \"$f\" /etc/sudoers.d/mimolid-\(uid); rm -f \"$f\""

    if sudoSupportsTouchID() && run("/usr/bin/sudo", ["/bin/sh", "-c", shell]).status == 0 {
        return true
    }

    let escaped = shell
        .replacingOccurrences(of: "\\", with: "\\\\")
        .replacingOccurrences(of: "\"", with: "\\\"")
    let source = "do shell script \"\(escaped)\" with prompt \"\(L("permission.prompt"))\" with administrator privileges"
    var error: NSDictionary?
    NSAppleScript(source: source)?.executeAndReturnError(&error)
    return error == nil
}

// Small helper process that restores normal sleep if the app crashes
func startWatchdog() {
    let script = "while kill -0 \(getpid()) 2>/dev/null; do sleep 15; done; "
        + "pgrep -x Mimolid >/dev/null || sudo -n /usr/bin/pmset -a disablesleep 0"
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/bin/sh")
    process.arguments = ["-c", script]
    process.standardOutput = FileHandle.nullDevice
    process.standardError = FileHandle.nullDevice
    try? process.run()
}

func menuBarIcon(filled: Bool) -> NSImage {
    let image = NSImage(size: NSSize(width: 18, height: 16), flipped: false) { _ in
        NSColor.black.set()
        let body = NSBezierPath(roundedRect: NSRect(x: 1.75, y: 4, width: 14.5, height: 8), xRadius: 2.2, yRadius: 2.2)
        body.lineWidth = 1.4
        body.stroke()
        if filled { body.fill() }
        NSBezierPath(rect: NSRect(x: 4.5, y: 1.9, width: 9, height: 1.2)).fill()
        if filled { NSGraphicsContext.current?.compositingOperation = .clear }
        NSBezierPath(ovalIn: NSRect(x: 12, y: 6, width: 2, height: 2)).fill()
        return true
    }
    image.isTemplate = true
    return image
}

func sleepWasReenabled() -> Bool {
    return run("/usr/bin/pmset", ["-g"]).output
        .range(of: "SleepDisabled\\s+0", options: .regularExpression) != nil
}

func onCharger() -> Bool {
    return run("/usr/bin/pmset", ["-g", "batt"]).output.contains("AC Power")
}

func batteryPercent() -> Int? {
    let output = run("/usr/bin/pmset", ["-g", "batt"]).output
    guard let range = output.range(of: "[0-9]+%", options: .regularExpression) else { return nil }
    return Int(output[range].dropLast())
}

func lidClosed() -> Bool {
    return run("/usr/sbin/ioreg", ["-r", "-k", "AppleClamshellState", "-d", "1"])
        .output.contains("\"AppleClamshellState\" = Yes")
}

func hasExternalDisplay() -> Bool {
    var count: UInt32 = 0
    var ids = [CGDirectDisplayID](repeating: 0, count: 16)
    CGGetActiveDisplayList(16, &ids, &count)
    return ids.prefix(Int(count)).contains { CGDisplayIsBuiltin($0) == 0 }
}

// MARK: - Local network access

struct NetworkService {
    let titleKey: String
    let settingsAnchor: String
    let address: (String) -> String
}

let networkServices = [
    NetworkService(titleKey: "access.ssh", settingsAnchor: "Services_RemoteLogin") { "ssh \(NSUserName())@\($0)" },
    NetworkService(titleKey: "access.screen", settingsAnchor: "Services_ScreenSharing") { "vnc://\($0)" },
    NetworkService(titleKey: "access.files", settingsAnchor: "Services_PersonalFileSharing") { "smb://\($0)" }
]

// Bonjour name that Apple devices on the same network can resolve, e.g. my-macbook.local
func bonjourName() -> String {
    let name = run("/usr/sbin/scutil", ["--get", "LocalHostName"]).output
        .trimmingCharacters(in: .whitespacesAndNewlines)
    return name.isEmpty ? "localhost" : name + ".local"
}

func localIPAddress() -> String? {
    var interfaces: [String] = []
    for line in run("/sbin/route", ["-n", "get", "default"]).output.split(separator: "\n") {
        let parts = line.split(separator: ":").map { $0.trimmingCharacters(in: .whitespaces) }
        if parts.count == 2 && parts[0] == "interface" { interfaces.append(parts[1]) }
    }
    interfaces += ["en0", "en1"]
    for name in interfaces {
        let address = run("/usr/sbin/ipconfig", ["getifaddr", name]).output
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if !address.isEmpty { return address }
    }
    return nil
}

// MARK: - Temperature

// Average chip temperature in Celsius from the Apple silicon sensors, without administrator rights.
// macOS has no public API for this, so the IOKit functions are looked up at run time.
// Returns nil on Intel Macs and wherever the sensors cannot be read.
final class ChipThermometer {
    private typealias Create = @convention(c) (UnsafeRawPointer?) -> UnsafeMutableRawPointer?
    private typealias SetMatching = @convention(c) (UnsafeRawPointer, UnsafeRawPointer) -> Int32
    private typealias CopyServices = @convention(c) (UnsafeRawPointer) -> UnsafeMutableRawPointer?
    private typealias CopyProperty = @convention(c) (UnsafeRawPointer, UnsafeRawPointer) -> UnsafeMutableRawPointer?
    private typealias CopyEvent = @convention(c) (UnsafeRawPointer, Int64, Int32, Int64) -> UnsafeMutableRawPointer?
    private typealias GetFloat = @convention(c) (UnsafeRawPointer, Int32) -> Double

    private let create: Create
    private let setMatching: SetMatching
    private let copyServices: CopyServices
    private let copyProperty: CopyProperty
    private let copyEvent: CopyEvent
    private let getFloat: GetFloat
    private var client: UnsafeMutableRawPointer?

    init?() {
        guard let library = dlopen("/System/Library/Frameworks/IOKit.framework/IOKit", RTLD_LAZY),
              let create = dlsym(library, "IOHIDEventSystemClientCreate"),
              let setMatching = dlsym(library, "IOHIDEventSystemClientSetMatching"),
              let copyServices = dlsym(library, "IOHIDEventSystemClientCopyServices"),
              let copyProperty = dlsym(library, "IOHIDServiceClientCopyProperty"),
              let copyEvent = dlsym(library, "IOHIDServiceClientCopyEvent"),
              let getFloat = dlsym(library, "IOHIDEventGetFloatValue") else { return nil }
        self.create = unsafeBitCast(create, to: Create.self)
        self.setMatching = unsafeBitCast(setMatching, to: SetMatching.self)
        self.copyServices = unsafeBitCast(copyServices, to: CopyServices.self)
        self.copyProperty = unsafeBitCast(copyProperty, to: CopyProperty.self)
        self.copyEvent = unsafeBitCast(copyEvent, to: CopyEvent.self)
        self.getFloat = unsafeBitCast(getFloat, to: GetFloat.self)
    }

    func celsius() -> Double? {
        if client == nil {
            guard let created = create(nil) else { return nil }
            // Apple vendor page, temperature sensor usage
            let matching = ["PrimaryUsagePage": 0xff00, "PrimaryUsage": 5] as NSDictionary
            _ = withExtendedLifetime(matching) {
                setMatching(created, Unmanaged.passUnretained(matching).toOpaque())
            }
            client = created
        }
        guard let client = client, let list = copyServices(client) else { return nil }
        let services = Unmanaged<CFArray>.fromOpaque(list).takeRetainedValue()
        let product = "Product" as NSString
        let temperatureEvent: Int64 = 15
        var values: [Double] = []
        for index in 0..<CFArrayGetCount(services) {
            guard let service = CFArrayGetValueAtIndex(services, index),
                  let property = copyProperty(service, Unmanaged.passUnretained(product).toOpaque()) else { continue }
            let object = Unmanaged<AnyObject>.fromOpaque(property).takeRetainedValue()
            guard let name = object as? String, isChipSensor(name),
                  let event = copyEvent(service, temperatureEvent, 0, 0) else { continue }
            let value = getFloat(event, Int32(temperatureEvent << 16))
            Unmanaged<AnyObject>.fromOpaque(event).release()
            // Sensors that are switched off report zero or nonsense
            if value > 0 && value < 130 { values.append(value) }
        }
        return values.isEmpty ? nil : values.reduce(0, +) / Double(values.count)
    }

    // Names differ between chips: "PMU tdie1" on most, "pACC MTR Temp Sensor1" on some
    private func isChipSensor(_ name: String) -> Bool {
        return name.contains("tdie") || name.hasPrefix("pACC MTR") || name.hasPrefix("eACC MTR")
    }
}

// Celsius or Fahrenheit, according to the system region
func temperatureText(_ celsius: Double) -> String {
    let formatter = MeasurementFormatter()
    formatter.unitStyle = .medium
    formatter.numberFormatter.maximumFractionDigits = 0
    return formatter.string(from: Measurement(value: celsius, unit: UnitTemperature.celsius))
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    let store = UserDefaults.standard
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    var timer: Timer?
    var unpluggedSince: Date?
    var hotSince: Date?
    var paused = false
    let thermometer = ChipThermometer()

    // Settings. heatLimit is a ProcessInfo.ThermalState raw value; 0 means off.
    var onlyCharging: Bool { return store.bool(forKey: "onlyCharging") }
    var batteryCutoff: Int { return store.integer(forKey: "batteryCutoff") }
    var heatLimit: Int { return store.integer(forKey: "heatLimit") }
    var showTemperature: Bool { return store.bool(forKey: "showTemperature") }

    var batteryIsLow: Bool {
        guard let percent = batteryPercent() else { return false }
        return percent <= batteryCutoff
    }

    var active: Bool {
        get { return store.bool(forKey: "active") }
        set { store.set(newValue, forKey: "active") }
    }
    // nil = no time limit
    var endDate: Date? {
        get {
            let value = store.double(forKey: "end")
            return value > 0 ? Date(timeIntervalSince1970: value) : nil
        }
        set { store.set(newValue?.timeIntervalSince1970 ?? 0, forKey: "end") }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let bundleID = Bundle.main.bundleIdentifier ?? "io.github.rootofarch.mimolid"
        if NSRunningApplication.runningApplications(withBundleIdentifier: bundleID).count > 1 { exit(0) }
        store.register(defaults: [
            "onlyCharging": true,
            "batteryCutoff": 20,
            "heatLimit": ProcessInfo.ThermalState.critical.rawValue
        ])
        startWatchdog()

        item.button?.target = self
        item.button?.action = #selector(clicked)
        item.button?.sendAction(on: [.leftMouseUp, .rightMouseUp])
        item.button?.imagePosition = .imageLeading

        // After a restart, resume only if time is left and the power settings allow it
        let expired = endDate.map { $0 <= Date() } ?? false
        if active && !expired && (onCharger() || (!onlyCharging && !batteryIsLow)) {
            if !setSleepDisabled(true) { active = false }
        } else {
            active = false
            _ = setSleepDisabled(false)
        }

        let t = Timer(timeInterval: 15, target: self, selector: #selector(tick), userInfo: nil, repeats: true)
        RunLoop.main.add(t, forMode: .common)
        timer = t
        refresh()
    }

    func applicationWillTerminate(_ notification: Notification) {
        _ = setSleepDisabled(false)
    }

    @objc func clicked() {
        let event = NSApp.currentEvent
        let right = event?.type == .rightMouseUp || (event?.modifierFlags.contains(.control) ?? false)
        if right {
            if active { stop(reason: nil) } else { start(days: nil) }
        } else {
            item.menu = buildMenu()
            item.button?.performClick(nil)
            item.menu = nil
        }
    }

    func buildMenu() -> NSMenu {
        let menu = NSMenu()
        let status = NSMenuItem(title: statusText(), action: nil, keyEquivalent: "")
        status.isEnabled = false
        menu.addItem(status)
        if let celsius = thermometer?.celsius() {
            let heat = NSMenuItem(title: L("status.temperature", temperatureText(celsius)), action: nil, keyEquivalent: "")
            heat.isEnabled = false
            menu.addItem(heat)
        }
        menu.addItem(.separator())
        for days in [1, 2, 3, 5, 7, 14, 30] {
            let entry = NSMenuItem(title: dayText(days), action: #selector(pickDays(_:)), keyEquivalent: "")
            entry.target = self
            entry.tag = days
            menu.addItem(entry)
        }
        add(menu, L("menu.custom"), #selector(pickCustom))
        add(menu, L("menu.forever"), #selector(pickForever))
        menu.addItem(.separator())
        if active { add(menu, L("menu.off"), #selector(turnOff)) }
        let access = NSMenuItem(title: L("access.title"), action: nil, keyEquivalent: "")
        access.submenu = buildAccessMenu()
        menu.addItem(access)
        let settings = NSMenuItem(title: L("settings.title"), action: nil, keyEquivalent: "")
        settings.submenu = buildSettingsMenu()
        menu.addItem(settings)
        let login = NSMenuItem(title: L("menu.login"), action: #selector(toggleLogin), keyEquivalent: "")
        login.target = self
        login.state = SMAppService.mainApp.status == .enabled ? .on : .off
        menu.addItem(login)
        add(menu, L("menu.quit"), #selector(quit))
        return menu
    }

    func buildSettingsMenu() -> NSMenu {
        let menu = NSMenu()
        menu.autoenablesItems = false
        let charging = NSMenuItem(title: L("settings.charging"), action: #selector(toggleOnlyCharging), keyEquivalent: "")
        charging.target = self
        charging.state = onlyCharging ? .on : .off
        menu.addItem(charging)

        let battery = NSMenuItem(title: L("settings.battery"), action: nil, keyEquivalent: "")
        battery.submenu = choiceMenu([5, 10, 20, 30, 50].map { (L("settings.percent", $0), $0) },
                                     selected: batteryCutoff, action: #selector(setBatteryCutoff(_:)))
        battery.isEnabled = !onlyCharging
        menu.addItem(battery)

        let heat = NSMenuItem(title: L("settings.heat"), action: nil, keyEquivalent: "")
        heat.submenu = choiceMenu([
            (L("settings.heatOff"), 0),
            (L("settings.heatHigh"), ProcessInfo.ThermalState.serious.rawValue),
            (L("settings.heatCritical"), ProcessInfo.ThermalState.critical.rawValue)
        ], selected: heatLimit, action: #selector(setHeatLimit(_:)))
        menu.addItem(heat)

        // Unavailable where the sensors cannot be read, such as on Intel Macs
        let temperature = NSMenuItem(title: L("settings.temperature"), action: #selector(toggleShowTemperature), keyEquivalent: "")
        temperature.target = self
        temperature.state = showTemperature ? .on : .off
        temperature.isEnabled = showTemperature || thermometer?.celsius() != nil
        menu.addItem(temperature)
        return menu
    }

    func choiceMenu(_ choices: [(String, Int)], selected: Int, action: Selector) -> NSMenu {
        let menu = NSMenu()
        for (title, value) in choices {
            let entry = NSMenuItem(title: title, action: action, keyEquivalent: "")
            entry.target = self
            entry.tag = value
            entry.state = value == selected ? .on : .off
            menu.addItem(entry)
        }
        return menu
    }

    @objc func toggleOnlyCharging() {
        store.set(!onlyCharging, forKey: "onlyCharging")
        tick()
    }

    @objc func setBatteryCutoff(_ sender: NSMenuItem) {
        store.set(sender.tag, forKey: "batteryCutoff")
        tick()
    }

    @objc func setHeatLimit(_ sender: NSMenuItem) {
        store.set(sender.tag, forKey: "heatLimit")
        tick()
    }

    @objc func toggleShowTemperature() {
        store.set(!showTemperature, forKey: "showTemperature")
        refresh()
    }

    func buildAccessMenu() -> NSMenu {
        let menu = NSMenu()
        let host = bonjourName()
        addCopy(menu, L("access.copy", host), host)
        if let ip = localIPAddress() { addCopy(menu, L("access.copy", ip), ip) }
        menu.addItem(.separator())
        for service in networkServices {
            let entry = NSMenuItem(title: L("access.open", L(service.titleKey)), action: #selector(openSharingSettings(_:)), keyEquivalent: "")
            entry.target = self
            entry.representedObject = service.settingsAnchor
            menu.addItem(entry)
        }
        menu.addItem(.separator())
        for service in networkServices {
            let address = service.address(host)
            addCopy(menu, L("access.copy", address), address)
        }
        return menu
    }

    func addCopy(_ menu: NSMenu, _ title: String, _ value: String) {
        let entry = NSMenuItem(title: title, action: #selector(copyValue(_:)), keyEquivalent: "")
        entry.target = self
        entry.representedObject = value
        menu.addItem(entry)
    }

    @objc func copyValue(_ sender: NSMenuItem) {
        guard let value = sender.representedObject as? String else { return }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(value, forType: .string)
    }

    // Opens the service's own section in System Settings > General > Sharing
    @objc func openSharingSettings(_ sender: NSMenuItem) {
        guard let anchor = sender.representedObject as? String,
              let url = URL(string: "x-apple.systempreferences:com.apple.Sharing-Settings.extension?\(anchor)") else { return }
        NSWorkspace.shared.open(url)
    }

    func dayText(_ days: Int) -> String {
        let formatter = DateComponentsFormatter()
        formatter.unitsStyle = .full
        formatter.allowedUnits = [.day]
        return formatter.string(from: DateComponents(day: days)) ?? L("badge.days", days)
    }

    func add(_ menu: NSMenu, _ title: String, _ action: Selector) {
        let entry = NSMenuItem(title: title, action: action, keyEquivalent: "")
        entry.target = self
        menu.addItem(entry)
    }

    func statusText() -> String {
        if !active {
            if let reason = store.string(forKey: "reason") { return L("status.offReason", L(reason)) }
            return L("status.off")
        }
        if paused { return L("status.paused") }
        guard let end = endDate else { return L("status.forever") }
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.setLocalizedDateFormatFromTemplate("EEEEdMMMMjmm")
        return L("status.until", formatter.string(from: end))
    }

    @objc func pickDays(_ sender: NSMenuItem) { start(days: sender.tag) }
    @objc func pickForever() { start(days: nil) }
    @objc func turnOff() { stop(reason: nil) }

    @objc func pickCustom() {
        let alert = NSAlert()
        alert.messageText = L("custom.title")
        alert.addButton(withTitle: L("custom.start"))
        alert.addButton(withTitle: L("custom.cancel"))
        let field = NSTextField(frame: NSRect(x: 0, y: 0, width: 120, height: 24))
        field.placeholderString = L("custom.placeholder")
        alert.accessoryView = field
        alert.window.initialFirstResponder = field
        NSApp.activate(ignoringOtherApps: true)
        guard alert.runModal() == .alertFirstButtonReturn else { return }
        let text = field.stringValue.trimmingCharacters(in: .whitespaces)
        guard let days = Int(text), (1...365).contains(days) else {
            warn(L("error.range"))
            return
        }
        start(days: days)
    }

    @objc func toggleLogin() {
        do {
            if SMAppService.mainApp.status == .enabled {
                try SMAppService.mainApp.unregister()
            } else {
                try SMAppService.mainApp.register()
            }
        } catch {
            warn(L("error.login", error.localizedDescription))
        }
    }

    @objc func quit() {
        stop(reason: nil)
        if active { return }
        NSApp.terminate(nil)
    }

    func start(days: Int?) {
        if !onCharger() {
            if onlyCharging {
                warn(L("error.charger"))
                return
            }
            if batteryIsLow {
                warn(L("error.battery", batteryCutoff))
                return
            }
        }
        guard setSleepDisabled(true) || (requestPermission() && setSleepDisabled(true)) else {
            warn(L("error.on"))
            return
        }
        endDate = days.flatMap { Calendar.current.date(byAdding: .day, value: $0, to: Date()) }
        active = true
        resetTracking()
        store.removeObject(forKey: "reason")
        refresh()
    }

    func stop(reason: String?) {
        guard active else { return }
        guard setSleepDisabled(false) || (reason == nil && requestPermission() && setSleepDisabled(false)) else {
            // No alert when turning off automatically; the next tick tries again
            if reason == nil { warn(L("error.off")) }
            return
        }
        active = false
        resetTracking()
        if let reason = reason { store.set(reason, forKey: "reason") } else { store.removeObject(forKey: "reason") }
        refresh()
        sleepIfLidClosed()
    }

    func resetTracking() {
        unpluggedSince = nil
        hotSince = nil
        paused = false
    }

    func sleepIfLidClosed() {
        if lidClosed() && !hasExternalDisplay() { run("/usr/bin/pmset", ["sleepnow"]) }
    }

    // Lets the Mac sleep while it is too hot and resumes once it has cooled down
    func updateHeat() {
        let state = ProcessInfo.processInfo.thermalState.rawValue
        if paused {
            let cool = state <= ProcessInfo.ThermalState.fair.rawValue
            if (heatLimit == 0 || cool) && setSleepDisabled(true) {
                paused = false
                hotSince = nil
            }
            return
        }
        guard heatLimit > 0 && state >= heatLimit else {
            hotSince = nil
            return
        }
        let since = hotSince ?? Date()
        hotSince = since
        // Critical heat pauses at once; high heat has to last a minute
        let critical = state >= ProcessInfo.ThermalState.critical.rawValue
        guard critical || Date().timeIntervalSince(since) >= 60 else { return }
        if setSleepDisabled(false) {
            paused = true
            refresh()
            sleepIfLidClosed()
        }
    }

    @objc func tick() {
        guard active else {
            if showTemperature { refresh() }
            return
        }
        if let end = endDate, end <= Date() {
            stop(reason: "reason.expired")
            return
        }
        if onCharger() {
            unpluggedSince = nil
        } else if !onlyCharging {
            unpluggedSince = nil
            if batteryIsLow { stop(reason: "reason.battery") }
        } else if let since = unpluggedSince {
            // Wait a minute so that a brief power cut does not end the mode
            if Date().timeIntervalSince(since) >= 60 { stop(reason: "reason.unplugged") }
        } else {
            unpluggedSince = Date()
        }
        guard active else { return }
        updateHeat()
        if !paused && sleepWasReenabled() { _ = setSleepDisabled(true) }
        refresh()
    }

    func refresh() {
        guard let button = item.button else { return }
        button.image = menuBarIcon(filled: active && !paused)
        var title = ""
        if active && paused {
            title = " ⏸"
        } else if active {
            if let end = endDate {
                let hours = max(1, Int((end.timeIntervalSinceNow / 3600).rounded(.up)))
                title = hours > 24 ? " " + L("badge.days", (hours + 23) / 24) : " " + L("badge.hours", hours)
            } else {
                title = " ∞"
            }
        }
        if showTemperature, let celsius = thermometer?.celsius() {
            title += (title.isEmpty ? " " : " · ") + temperatureText(celsius)
        }
        button.title = title
        button.toolTip = "Mimolid: " + statusText()
    }

    func warn(_ text: String) {
        let alert = NSAlert()
        alert.messageText = "Mimolid"
        alert.informativeText = text
        NSApp.activate(ignoringOtherApps: true)
        alert.runModal()
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
