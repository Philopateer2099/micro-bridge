import MicroKit
import SwiftUI

/// A control on the pad that the config file can bind.
enum PadControl: Hashable {
    /// The six Agent Keys share one binding.
    case agents
    case key(String)
    case dial
    case stick

    var title: String {
        switch self {
        case .agents: "Agent Keys"
        case let .key(name): Self.keyTitles[name] ?? name
        case .dial: "Dial"
        case .stick: "Stick"
        }
    }

    /// The name the config file uses.
    var fileName: String {
        switch self {
        case .agents: "agentKeys"
        case let .key(name): "keys." + name
        case .dial: "dial"
        case .stick: "stick"
        }
    }

    static let keyTitles = Config.controlTitles.filter { ["ACT06", "ACT07", "ACT08", "ACT09", "WIDE", "ACT12"].contains($0.key) }
}

extension Color {
    init(rgb: UInt32) {
        self.init(.sRGB, red: Double((rgb >> 16) & 0xFF) / 255, green: Double((rgb >> 8) & 0xFF) / 255,
                  blue: Double(rgb & 0xFF) / 255)
    }

    /// Dark enough that white reads better on it than black.
    var isDeep: Bool {
        guard let rgb else { return false }
        func part(_ shift: UInt32) -> Double { pow(Double((rgb >> shift) & 0xFF) / 255, 2.2) }
        return 0.2126 * part(16) + 0.7152 * part(8) + 0.0722 * part(0) < 0.25
    }

    /// 0xRRGGBB in sRGB, or nil for a color that has no such form.
    var rgb: UInt32? {
        guard let color = NSColor(self).usingColorSpace(.sRGB) else { return nil }
        func part(_ value: CGFloat) -> UInt32 { UInt32((min(max(value, 0), 1) * 255).rounded()) }
        return part(color.redComponent) << 16 | part(color.greenComponent) << 8 | part(color.blueComponent)
    }
}

/// What is printed on one of the lower keys.
enum KeyFace: Equatable {
    case symbol(String)
    case text(String)
    case blank
}

/// The pad from above: a picture of it with its lights off, and over that what each lamp adds, in
/// the color the session has. The same in a light and a dark window.
struct PadDrawing: View {
    var slots: [AgentStatus]
    var pulsing: Set<Int> = []
    /// The Agent Keys whose sessions are pinned.
    var pinned: Set<Int> = []
    /// The Agent Keys whose light is dim: on Orca's layer, a key whose chat is closed.
    var dim: Set<Int> = []
    var color: (AgentStatus) -> Color
    /// What to print on each of the lower keys, by the key's name in the file.
    var faces: [String: KeyFace] = [:]
    /// What each lower key runs, in words, by the key's name in the file. A key's picture says
    /// nothing to a screen reader, and its stock name ("Close" for a cross) says the wrong thing.
    var names: [String: String] = [:]
    var selection: PadControl?
    /// False where the drawing shows the layout and not what the pad is doing: the lights are then
    /// all off, and nothing is said about them.
    var showsLights = true
    /// The width of the pad's case.
    var width: CGFloat = 256
    var tapped: (PadControl, Int?) -> Void = { _, _ in }

    private var height: CGFloat { width * PadMap.padShape }

    /// One place on the pad.
    enum Spot: Equatable {
        case dial, stick, layerButton
        case agent(Int)
        /// A lower key, and how many places wide it is.
        case key(String, wide: Int)
    }

    /// The pad as it is built, row by row from the top. The controls are read out in this order.
    static let rows: [[Spot]] = [
        [.dial, .agent(0), .agent(1), .stick],
        [.agent(2), .agent(3), .agent(4), .agent(5)],
        [.key("ACT06", wide: 1), .key("ACT07", wide: 1), .key("ACT08", wide: 1), .key("ACT09", wide: 1)],
        [.layerButton, .key("WIDE", wide: 2), .key("ACT12", wide: 1)],
    ]

    /// Where a control is in the picture, as parts of its width and height.
    static func place(_ spot: Spot) -> CGRect {
        switch spot {
        case .dial: PadMap.dial
        case .stick: PadMap.stick
        case .layerButton: PadMap.layerButton
        case let .agent(slot): PadMap.agents[slot]
        case let .key(name, _): PadMap.keys[name] ?? .zero
        }
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            PadPictures.pad.resizable().interpolation(.high).frame(width: width, height: height)
                .shadow(color: .black.opacity(0.28), radius: width * 0.03, y: width * 0.02)
                .accessibilityHidden(true)
            if showsLights {
                ForEach(0 ..< PadMap.lights.count, id: \.self) { lamp($0) }
            }
            ForEach(Self.rows.flatMap { $0 }.indices, id: \.self) { index in
                let spot = Self.rows.flatMap { $0 }[index]
                control(spot).offset(x: Self.place(spot).minX * width, y: Self.place(spot).minY * height)
            }
        }
        .frame(width: width, height: height, alignment: .topLeading)
    }

    private func size(_ spot: Spot) -> CGSize {
        CGSize(width: Self.place(spot).width * width, height: Self.place(spot).height * height)
    }

    // MARK: The lights

    @ViewBuilder private func lamp(_ slot: Int) -> some View {
        let status = slots.indices.contains(slot) ? slots[slot] : .off
        if status != .off {
            let place = PadMap.lights[slot]
            Lamp(light: color(status), color: PadPictures.padLights[slot].color, white: PadPictures.padLights[slot].white)
                .opacity(dim.contains(slot) ? 0.3 : 1)
                .modifier(Breathing(on: pulsing.contains(slot)))
                .frame(width: place.width * width, height: place.height * height)
                .offset(x: place.minX * width, y: place.minY * height)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    // MARK: The controls

    @ViewBuilder private func control(_ spot: Spot) -> some View {
        switch spot {
        case .dial: plain(spot, .dial, Circle())
        case .stick: plain(spot, .stick, RoundedRectangle(cornerRadius: width * 0.03, style: .continuous))
        case .layerButton: layerButton
        case let .agent(slot): agent(slot)
        case let .key(name, _): key(spot, name)
        }
    }

    private var cap: RoundedRectangle { RoundedRectangle(cornerRadius: width * 0.036, style: .continuous) }

    private func agent(_ slot: Int) -> some View {
        let status = slots.indices.contains(slot) ? slots[slot] : .off
        let says = showsLights
            ? "Agent Key \(slot + 1): \(status.label)" + (pinned.contains(slot) ? ", pinned" : "") + (dim.contains(slot) ? ", closed" : "")
            : "Agent Key \(slot + 1)"
        let size = size(.agent(slot))
        return Button {
            tapped(.agents, slot)
        } label: {
            ZStack {
                Text("\(slot + 1)")
                    .font(.system(size: width * 0.037, weight: .bold, design: .rounded))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                if pinned.contains(slot) {
                    Image(systemName: "pin.fill")
                        .font(.system(size: width * 0.03, weight: .semibold))
                        .rotationEffect(.degrees(45))
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                }
            }
            .foregroundStyle(ink(slot, status))
            .padding(.horizontal, size.width * 0.19)
            .padding(.top, size.height * 0.1)
            .frame(width: size.width, height: size.height)
            .overlay(ring(cap, on: selection == .agents))
            .contentShape(cap)
        }
        .buttonStyle(.plain)
        .help(says)
        .accessibilityLabel(says)
    }

    /// White on a deep color, black on a light one, and black while the light goes up and down or is dim.
    private func ink(_ slot: Int, _ status: AgentStatus) -> Color {
        let steady = showsLights && status != .off && !pulsing.contains(slot) && !dim.contains(slot)
        return steady && color(status).isDeep ? .white : .black.opacity(0.75)
    }

    private func key(_ spot: Spot, _ name: String) -> some View {
        let title = PadControl.key(name).title
        let says = names[name].map { "\(title): \($0)" } ?? title
        let size = size(spot), place = Self.place(spot), middle = PadMap.faces[name] ?? .zero
        return Button {
            tapped(.key(name), nil)
        } label: {
            FaceMark(face: faces[name] ?? .blank, size: width * 0.062)
                .frame(maxWidth: size.width * 0.8)
                .position(x: (middle.x - place.minX) * width, y: (middle.y - place.minY) * height)
                .frame(width: size.width, height: size.height)
                .overlay(ring(cap, on: selection == .key(name)))
                .contentShape(cap)
        }
        .buttonStyle(.plain)
        .help(says)
        .accessibilityLabel(says)
    }

    /// The line around the control that is being set up, a little outside it.
    private func ring(_ shape: some InsettableShape, on: Bool) -> some View {
        shape.inset(by: -width * 0.006).strokeBorder(Color.accentColor, lineWidth: max(2, width * 0.01)).opacity(on ? 1 : 0)
    }

    /// The dial or the stick: the picture shows it, this takes the click.
    private func plain(_ spot: Spot, _ control: PadControl, _ shape: some InsettableShape) -> some View {
        let size = size(spot)
        return Button {
            tapped(control, nil)
        } label: {
            Color.clear.frame(width: size.width, height: size.height)
                .overlay(ring(shape, on: selection == control))
                .contentShape(shape)
        }
        .buttonStyle(.plain)
        .help(control.title)
        .accessibilityLabel(control.title)
    }

    /// The round button that changes the layer. The bridge reads it and binds nothing to it.
    private var layerButton: some View {
        let size = size(.layerButton)
        return Color.clear.frame(width: size.width, height: size.height).contentShape(Circle())
            .help("The layer button. MicroBridge works on layer 1.")
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("The layer button. MicroBridge works on layer 1.")
    }
}

/// The pictures of the pad, cut from a 3D model of it (tools/pad in the micro-bridge-site repository).
@MainActor enum PadPictures {
    /// What a lamp adds to a dark key: where its color goes, and where it is so bright that it is white.
    struct Light {
        var color: Image
        var white: Image
    }

    /// The picture files inside the program.
    enum File {
        case pad, padLights, key, keyLight, cap

        var bytes: [UInt8] {
            switch self {
            case .pad: PackageResources.pad_avif
            case .padLights: PackageResources.pad_lights_avif
            case .key: PackageResources.key_avif
            case .keyLight: PackageResources.key_light_avif
            case .cap: PackageResources.cap_avif
            }
        }
    }

    static let pad = image(.pad)
    static let key = image(.key)
    static let cap = image(.cap)
    static let padLights = lights(.padLights, count: 6)
    static let keyLight = lights(.keyLight, count: 1)[0]

    private static func decode(_ file: File) -> CGImage? {
        CGImageSourceCreateWithData(Data(file.bytes) as CFData, nil).flatMap { CGImageSourceCreateImageAtIndex($0, 0, nil) }
    }

    /// Height over width, or nil when the picture cannot be read.
    static func shape(of file: File) -> CGFloat? {
        decode(file).map { CGFloat($0.height) / CGFloat($0.width) }
    }

    private static func image(_ file: File) -> Image {
        decode(file).map { Image(decorative: $0, scale: 1) } ?? Image(nsImage: NSImage())
    }

    /// One picture holds every lamp: the colors in the first row, the white in the second.
    private static func lights(_ file: File, count: Int) -> [Light] {
        let sheet = decode(file)
        func cell(_ column: Int, _ row: Int) -> Image {
            guard let sheet else { return Image(nsImage: NSImage()) }
            let width = sheet.width / count, height = sheet.height / 2
            return sheet.cropping(to: CGRect(x: column * width, y: row * height, width: width, height: height))
                .map { Image(decorative: $0, scale: 1) } ?? Image(nsImage: NSImage())
        }
        return (0 ..< count).map { Light(color: cell($0, 0), white: cell($0, 1)) }
    }
}

/// The light of one key, to lay over the picture of it.
struct Lamp: View {
    var light: Color
    var color: Image
    var white: Image

    var body: some View {
        ZStack {
            color.renderingMode(.template).resizable().interpolation(.high).foregroundStyle(light)
            white.renderingMode(.template).resizable().interpolation(.high).foregroundStyle(Color.white)
        }
    }
}

/// An Agent Key on its own. `light` is nil for a key with no light on.
struct AgentCap: View {
    var light: Color?
    var width: CGFloat

    var body: some View {
        ZStack {
            PadPictures.key.resizable().interpolation(.high)
            if let light { Lamp(light: light, color: PadPictures.keyLight.color, white: PadPictures.keyLight.white) }
        }
        .frame(width: width, height: width * PadMap.keyShape)
    }
}

/// A white key on its own, with a picture of what it does.
struct CommandCap: View {
    var face: KeyFace
    var width: CGFloat

    var body: some View {
        PadPictures.cap.resizable().interpolation(.high)
            .frame(width: width, height: width * PadMap.keyShape)
            .overlay {
                FaceMark(face: face, size: width * 0.34)
                    .frame(maxWidth: width * 0.5)
                    .position(x: width * PadMap.keyFace.x, y: width * PadMap.keyShape * PadMap.keyFace.y)
            }
    }
}

/// What is printed on a white key. `size` is the size of the picture.
private struct FaceMark: View {
    var face: KeyFace
    var size: CGFloat

    var body: some View {
        switch face {
        case let .symbol(name):
            Image(systemName: name).font(.system(size: size, weight: .medium)).foregroundStyle(Color.black.opacity(0.82))
        case let .text(text):
            Text(text)
                .font(.system(size: size * 0.6, weight: .semibold, design: .rounded))
                .textCase(.uppercase)
                .foregroundStyle(Color.black.opacity(0.82))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        case .blank:
            EmptyView()
        }
    }
}

/// Fades a light down and back up, like the pad does for the session on screen.
struct Breathing: ViewModifier {
    var on: Bool

    func body(content: Content) -> some View {
        if on {
            content.phaseAnimator([1.0, 0.4]) { view, opacity in
                view.opacity(opacity)
            } animation: { _ in
                .easeInOut(duration: 1.2)
            }
        } else {
            content
        }
    }
}
