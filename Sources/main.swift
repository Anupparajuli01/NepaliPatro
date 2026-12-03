import Cocoa
import Foundation

class AppDelegate: NSObject, NSApplicationDelegate {

    var statusItem: NSStatusItem!
    var timer: Timer?
    var engine: NepaliCalendar?
    let preferences = DisplayPreferences()
    let dynamicIcon = DynamicIcon()

    let nepalZone =
        TimeZone(identifier: "Asia/Kathmandu")!

    let timeFormatter: DateFormatter = {

        let formatter = DateFormatter()

        formatter.locale =
            Locale(identifier: "en_US_POSIX")

        formatter.timeZone =
            TimeZone(identifier: "Asia/Kathmandu")!

        formatter.dateFormat = "h:mm a"

        return formatter
    }()

    func applicationDidFinishLaunching(
        _ notification: Notification
    ) {

        statusItem = NSStatusBar.system.statusItem(
            withLength: NSStatusItem.variableLength
        )

        do {
            engine = try NepaliCalendar()
        } catch {
            print("Calendar loading failed: \(error)")
        }

        applyDockVisibility()
        createMenu()
        updateDisplay()

        timer = Timer.scheduledTimer(
            timeInterval: 1,
            target: self,
            selector: #selector(updateDisplay),
            userInfo: nil,
            repeats: true
        )

        if let timer = timer {
            RunLoop.main.add(timer, forMode: .common)
        }
    }


    @objc func updateDisplay() {

        let now = Date()

        if preferences.showDockIcon,
           let engine = engine,
           let nepali = try? engine.convert(now) {

            dynamicIcon.update(date: nepali)
        }

        timeFormatter.dateFormat =
            preferences.use24Hour ? "HH:mm" : "h:mm a"

        var sections: [String] = []

        if preferences.showTime {
            sections.append(
                preferences.formatDigits(
                    timeFormatter.string(from: now)
                )
            )
        }

        let wantsDate =
            preferences.showWeekday ||
            preferences.showMonthDate ||
            preferences.showYear

        if wantsDate {

            if let engine = engine,
               let nepali = try? engine.convert(now) {

                var dateParts: [String] = []

                if preferences.showWeekday {
                    dateParts.append(nepali.weekdayName)
                }

                if preferences.showMonthDate {

                    let month =
                        NepaliDate.months[nepali.month - 1]

                    let day = preferences.formatDigits(
                        String(nepali.day)
                    )

                    dateParts.append("\(month) \(day)")
                }

                if preferences.showYear {
                    dateParts.append(
                        preferences.formatDigits(
                            String(nepali.year)
                        )
                    )
                }

                if !dateParts.isEmpty {
                    sections.append(
                        dateParts.joined(separator: ", ")
                    )
                }

            } else {
                sections.append("Date unavailable")
            }
        }

        statusItem.button?.title = sections.isEmpty
            ? "🇳🇵"
            : "🇳🇵 " + sections.joined(separator: " | ")
    }

    func addToggle(
        _ menu: NSMenu,
        title: String,
        tag: Int,
        enabled: Bool
    ) {

        let item = NSMenuItem(
            title: title,
            action: #selector(togglePreference(_:)),
            keyEquivalent: ""
        )

        item.target = self
        item.tag = tag
        item.state = enabled ? .on : .off

        menu.addItem(item)
    }

    func applyDockVisibility() {

        if preferences.showDockIcon {

            NSApp.setActivationPolicy(.regular)

            if let engine = engine,
               let nepali = try? engine.convert(Date()) {

                dynamicIcon.update(
                    date: nepali,
                    force: true
                )
            }

        } else {
            NSApp.setActivationPolicy(.accessory)
        }
    }

    func createMenu() {

        let menu = NSMenu()

        let heading = NSMenuItem(
            title: "Display Preferences",
            action: nil,
            keyEquivalent: ""
        )

        heading.isEnabled = false
        menu.addItem(heading)

        addToggle(
            menu,
            title: "Show Time",
            tag: 1,
            enabled: preferences.showTime
        )

        let formatMenu = NSMenu()

        addToggle(
            formatMenu,
            title: "12-hour",
            tag: 7,
            enabled: !preferences.use24Hour
        )

        addToggle(
            formatMenu,
            title: "24-hour",
            tag: 8,
            enabled: preferences.use24Hour
        )

        let formatItem = NSMenuItem(
            title: "Time Format",
            action: nil,
            keyEquivalent: ""
        )

        formatItem.submenu = formatMenu
        menu.addItem(formatItem)

        menu.addItem(.separator())

        addToggle(
            menu,
            title: "Show Weekday",
            tag: 2,
            enabled: preferences.showWeekday
        )

        addToggle(
            menu,
            title: "Show Month and Date",
            tag: 3,
            enabled: preferences.showMonthDate
        )

        addToggle(
            menu,
            title: "Show Year",
            tag: 4,
            enabled: preferences.showYear
        )

        addToggle(
            menu,
            title: "Nepali Numerals",
            tag: 5,
            enabled: preferences.nepaliNumerals
        )

        menu.addItem(.separator())

        addToggle(
            menu,
            title: "Show Dynamic Dock Icon",
            tag: 20,
            enabled: preferences.showDockIcon
        )

        menu.addItem(.separator())

        addToggle(
            menu,
            title: "Launch at Login",
            tag: 21,
            enabled: LoginManager.isEnabled
        )

        menu.addItem(.separator())

        let timeOnly = NSMenuItem(
            title: "Time Only",
            action: #selector(applyPreset(_:)),
            keyEquivalent: ""
        )

        timeOnly.target = self
        timeOnly.tag = 10
        menu.addItem(timeOnly)

        let fullDisplay = NSMenuItem(
            title: "Full Date and Time",
            action: #selector(applyPreset(_:)),
            keyEquivalent: ""
        )

        fullDisplay.target = self
        fullDisplay.tag = 11
        menu.addItem(fullDisplay)

        menu.addItem(.separator())

        let exportItem = NSMenuItem(
            title: "Export Nepali Calendar (.ics)",
            action: #selector(exportCalendar),
            keyEquivalent: ""
        )

        exportItem.target = self
        menu.addItem(exportItem)

        menu.addItem(.separator())

        menu.addItem(
            NSMenuItem(
                title: "Quit NepaliPatro",
                action: #selector(NSApplication.terminate(_:)),
                keyEquivalent: "q"
            )
        )

        statusItem.menu = menu
    }

    @objc func togglePreference(_ sender: NSMenuItem) {

        switch sender.tag {

        case 1:
            preferences.showTime.toggle()

        case 2:
            preferences.showWeekday.toggle()

        case 3:
            preferences.showMonthDate.toggle()

        case 4:
            preferences.showYear.toggle()

        case 5:
            preferences.nepaliNumerals.toggle()

        case 21:
            do {
                try LoginManager.toggle()
            } catch {
                let alert = NSAlert()
                alert.messageText = "Login Item Error"
                alert.informativeText = error.localizedDescription
                alert.runModal()
            }

        case 20:
            preferences.showDockIcon.toggle()
            applyDockVisibility()

        case 7:
            preferences.use24Hour = false

        case 8:
            preferences.use24Hour = true

        default:
            break
        }

        updateDisplay()
        createMenu()
    }

    @objc func applyPreset(_ sender: NSMenuItem) {

        if sender.tag == 10 {
            preferences.timeOnly()
        } else {
            preferences.fullDisplay()
        }

        updateDisplay()
        createMenu()
    }

    @objc func exportCalendar() {

        guard let engine = engine else {
            showError("Calendar dataset could not be loaded.")
            return
        }

        let currentYear =
            NepaliCalendar.nepalCalendar.component(
                .year,
                from: Date()
            )

        let endYear = min(currentYear + 5, 2033)

        do {

            let content = try ICSExporter.generate(
                engine: engine,
                startYear: currentYear,
                endYear: endYear
            )

            let panel = NSSavePanel()

            panel.title = "Export Nepali Calendar"

            panel.nameFieldStringValue =
                "NepaliPatro-\(currentYear)-\(endYear).ics"

            panel.directoryURL =
                FileManager.default.urls(
                    for: .downloadsDirectory,
                    in: .userDomainMask
                ).first

            NSApp.activate(ignoringOtherApps: true)

            if panel.runModal() == .OK,
               let url = panel.url {

                try content.write(
                    to: url,
                    atomically: true,
                    encoding: .utf8
                )

                NSWorkspace.shared.activateFileViewerSelecting(
                    [url]
                )
            }

        } catch {
            showError(error.localizedDescription)
        }
    }

    func showError(_ message: String) {

        let alert = NSAlert()

        alert.messageText = "NepaliPatro"
        alert.informativeText = message
        alert.alertStyle = .warning
        alert.addButton(withTitle: "OK")

        NSApp.activate(ignoringOtherApps: true)
        alert.runModal()
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()

app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
