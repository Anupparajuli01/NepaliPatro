import Cocoa
import Foundation

final class DynamicIcon {

    private var lastDate: String = ""

    func update(
        date: NepaliDate,
        force: Bool = false
    ) {

        let dateKey =
            "\(date.year)-\(date.month)-\(date.day)"

        guard force || dateKey != lastDate else {
            return
        }

        lastDate = dateKey

        let month = NepaliDate.months[date.month - 1]
        let day = NepaliDate.digits(date.day)

        NSApp.applicationIconImage = render(
            month: month,
            day: day
        )

        NSApp.dockTile.display()
    }

    func render(
        month: String,
        day: String
    ) -> NSImage {

        let size = NSSize(width: 512, height: 512)
        let image = NSImage(size: size)

        image.lockFocus()

        let bounds = NSRect(
            x: 36,
            y: 36,
            width: 440,
            height: 440
        )

        let shape = NSBezierPath(
            roundedRect: bounds,
            xRadius: 94,
            yRadius: 94
        )

        // Outer shadow

        NSGraphicsContext.saveGraphicsState()

        let shadow = NSShadow()
        shadow.shadowColor =
            NSColor.black.withAlphaComponent(0.24)
        shadow.shadowBlurRadius = 18
        shadow.shadowOffset = NSSize(
            width: 0,
            height: -9
        )

        shadow.set()

        NSColor.white.setFill()
        shape.fill()

        NSGraphicsContext.restoreGraphicsState()

        // Calendar body

        NSGraphicsContext.saveGraphicsState()

        shape.addClip()

        let bodyGradient = NSGradient(
            starting: NSColor(
                calibratedWhite: 1.0,
                alpha: 1
            ),
            ending: NSColor(
                calibratedWhite: 0.92,
                alpha: 1
            )
        )

        bodyGradient?.draw(
            in: bounds,
            angle: -90
        )

        // Red month header

        let header = NSRect(
            x: 36,
            y: 326,
            width: 440,
            height: 150
        )

        let headerGradient = NSGradient(
            starting: NSColor(
                red: 1.0,
                green: 0.22,
                blue: 0.24,
                alpha: 1
            ),
            ending: NSColor(
                red: 0.78,
                green: 0.03,
                blue: 0.10,
                alpha: 1
            )
        )

        headerGradient?.draw(
            in: header,
            angle: -90
        )

        // Nepali month

        drawCentered(
            month,
            in: NSRect(
                x: 56,
                y: 337,
                width: 400,
                height: 112
            ),
            fontSize: 65,
            color: .white
        )

        // Nepali date

        drawCentered(
            day,
            in: NSRect(
                x: 48,
                y: 48,
                width: 416,
                height: 270
            ),
            fontSize: 235,
            color: NSColor(
                calibratedWhite: 0.08,
                alpha: 1
            )
        )

        NSGraphicsContext.restoreGraphicsState()

        // Subtle outline

        NSColor.black
            .withAlphaComponent(0.10)
            .setStroke()

        shape.lineWidth = 1.5
        shape.stroke()

        image.unlockFocus()

        return image
    }

    private func drawCentered(
        _ text: String,
        in rect: NSRect,
        fontSize: CGFloat,
        color: NSColor
    ) {

        var size = fontSize

        var attributes: [NSAttributedString.Key: Any] = [:]

        var measured = NSSize.zero

        repeat {

            let font = NSFont(
                name: "KohinoorDevanagari-Semibold",
                size: size
            ) ?? NSFont.systemFont(
                ofSize: size,
                weight: .semibold
            )

            attributes = [
                .font: font,
                .foregroundColor: color
            ]

            measured = (text as NSString).size(
                withAttributes: attributes
            )

            if measured.width <= rect.width &&
               measured.height <= rect.height {
                break
            }

            size *= 0.95

        } while size > 10

        let point = NSPoint(
            x: rect.midX - measured.width / 2,
            y: rect.midY - measured.height / 2
        )

        (text as NSString).draw(
            at: point,
            withAttributes: attributes
        )
    }
}
