import Cocoa

@main
struct GenerateIcon {

    static func main() throws {

        _ = NSApplication.shared

        let calendar = try NepaliCalendar()
        let today = try calendar.convert(Date())

        let icon = DynamicIcon().render(
            month: NepaliDate.months[today.month - 1],
            day: NepaliDate.digits(today.day)
        )

        guard let tiff = icon.tiffRepresentation,
              let bitmap = NSBitmapImageRep(data: tiff),
              let png = bitmap.representation(
                using: .png,
                properties: [:]
              )
        else {
            fatalError("Icon generation failed.")
        }

        try png.write(
            to: URL(
                fileURLWithPath: "Resources/AppIcon.png"
            )
        )

        print("Application icon generated.")
    }
}
