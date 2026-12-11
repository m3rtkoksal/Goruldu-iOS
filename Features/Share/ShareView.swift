import Photos
import SwiftUI

/// The whole deck as a swipeable row of story-shaped previews. Share sends the card in view;
/// Save puts every card in Photos.
struct ShareView: View {
    @Environment(\.dismiss) private var dismiss

    let report: ChatReport
    let card: StoryCard
    let roasts: [Roast]
    var premium = false
    var viewerName = ""
    var highlights: ChatHighlights?
    var reading: ChatReading?

    @State private var hidesNames = false
    @State private var export: Export = .rendering
    @State private var saveState: SaveState = .idle
    @State private var current: Int?

    private enum Export: Equatable {
        case rendering
        case ready([URL])
        case failed
    }

    private enum SaveState: Equatable {
        case idle
        case saving
        case saved
        case denied
        case failed
    }

    private var contents: [ShareContent] {
        ShareContent.deck(
            report: report, roasts: roasts, hideNames: hidesNames,
            premium: premium, viewerName: viewerName, highlights: highlights, reading: reading
        )
    }

    private var index: Int {
        min(max(current ?? 0, 0), max(contents.count - 1, 0))
    }

    var body: some View {
        let items = contents
        VStack(spacing: 0) {
            NavBar(
                title: L10n.tr("story.share"),
                leading: IconButton(symbol: Symbol.back, label: L10n.tr("common.back")) { dismiss() }
            )
            .padding(.horizontal, 24)

            GeometryReader { proxy in
                let boxHeight = max(200, min(proxy.size.height - 34, 560))
                let boxWidth = boxHeight * 9 / 16
                VStack(spacing: 16) {
                    ScrollView(.horizontal) {
                        LazyHStack(spacing: 14) {
                            ForEach(Array(items.enumerated()), id: \.offset) { position, item in
                                preview(item, width: boxWidth, height: boxHeight)
                                    .id(position)
                            }
                        }
                        .scrollTargetLayout()
                    }
                    .scrollIndicators(.hidden)
                    .scrollTargetBehavior(.viewAligned)
                    .scrollPosition(id: $current)
                    .safeAreaPadding(.horizontal, max(0, (proxy.size.width - boxWidth) / 2))
                    .frame(height: boxHeight)
                    if items.count > 1 {
                        dots(count: items.count)
                    }
                }
                .frame(width: proxy.size.width, height: proxy.size.height)
            }
            .padding(.vertical, 12)

            VStack(spacing: 0) {
                Toggle(isOn: $hidesNames) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(verbatim: L10n.tr("share.hide.title"))
                            .font(.ui(15, .bold))
                            .foregroundStyle(Palette.paper)
                        Text(verbatim: L10n.tr("share.hide.hint", report.talker.name, Format.masked(report.talker.name)))
                            .font(.ui(12.5))
                            .foregroundStyle(Palette.muted)
                            .lineLimit(2)
                    }
                }
                .tint(Palette.lime)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Palette.ink2, in: RoundedRectangle(cornerRadius: 18, style: .continuous))

                if let message = statusMessage {
                    Text(verbatim: message)
                        .font(.ui(13, .semibold))
                        .foregroundStyle(saveState == .saved ? Palette.lime : Palette.pink)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 10)
                }

                HStack(spacing: 10) {
                    shareButton(items)
                    Button {
                        save()
                    } label: {
                        HStack(spacing: 8) {
                            if saveState == .saving {
                                Spinner(tint: Palette.paper)
                            } else {
                                Image(systemName: Symbol.download).font(.system(size: 16, weight: .bold))
                                Text(verbatim: items.count > 1
                                    ? L10n.tr("share.saveAll", Format.number(items.count))
                                    : L10n.tr("share.save"))
                            }
                        }
                    }
                    .buttonStyle(PrimaryButtonStyle(kind: .ghost))
                    .disabled(!isReady || saveState == .saving)
                }
                .padding(.top, 14)
            }
            .padding(.horizontal, 24)
        }
        .padding(.top, 8)
        .padding(.bottom, 6)
        .background(Palette.ink.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .onAppear {
            if current == nil { current = ShareContent.startIndex(of: card, in: items) }
        }
        .task(id: hidesNames) { render() }
    }

    /// Every preview has the same 9:16 box; a taller image is scaled down inside it on its own colour.
    private func preview(_ item: ShareContent, width: CGFloat, height: CGFloat) -> some View {
        let natural = ShareCardView.canvasSize(for: item)
        let scale = min(width / natural.width, height / natural.height)
        return ShareCardView(content: item)
            .frame(width: natural.width, height: natural.height)
            .scaleEffect(scale)
            .frame(width: natural.width * scale, height: natural.height * scale)
            .frame(width: width, height: height)
            .background(StoryTheme.theme(for: item.card).background)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .shadow(color: Color.black.opacity(0.45), radius: 20, x: 0, y: 14)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(verbatim: item.spoken))
    }

    private func dots(count: Int) -> some View {
        HStack(spacing: 6) {
            ForEach(0..<count, id: \.self) { position in
                Capsule()
                    .fill(position == index ? Palette.lime : Palette.paper.opacity(0.3))
                    .frame(width: position == index ? 18 : 6, height: 6)
            }
        }
        .animation(.easeOut(duration: 0.2), value: index)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: L10n.tr("story.page", String(index + 1), String(count))))
    }

    @ViewBuilder private func shareButton(_ items: [ShareContent]) -> some View {
        let label = items.count > 1 ? L10n.tr("share.current") : L10n.tr("story.share")
        if case .ready(let urls) = export, urls.indices.contains(index), items.indices.contains(index) {
            ShareLink(
                items: [urls[index], StoreLink.url],
                subject: Text(verbatim: L10n.tr("brand.name")),
                message: Text(verbatim: items[index].invite)
            ) {
                HStack(spacing: 8) {
                    Image(systemName: Symbol.upload).font(.system(size: 16, weight: .bold))
                    Text(verbatim: label)
                }
            }
            .buttonStyle(PrimaryButtonStyle(kind: .lime))
        } else {
            Button {} label: {
                if export == .rendering {
                    Spinner(tint: Palette.ink)
                } else {
                    Text(verbatim: label)
                }
            }
            .buttonStyle(PrimaryButtonStyle(kind: .lime))
            .disabled(true)
        }
    }

    private var isReady: Bool {
        if case .ready(let urls) = export { return !urls.isEmpty }
        return false
    }

    private var statusMessage: String? {
        if export == .failed { return L10n.tr("share.error.render") }
        switch saveState {
        case .idle, .saving: return nil
        case .saved: return L10n.tr("share.saved")
        case .denied: return L10n.tr("share.error.denied")
        case .failed: return L10n.tr("share.error.save")
        }
    }

    /// Renders every card to a PNG, three times the card's point size.
    private func render() {
        export = .rendering
        saveState = .idle
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("goruldu-share", isDirectory: true)
        do {
            if FileManager.default.fileExists(atPath: folder.path) {
                try FileManager.default.removeItem(at: folder)
            }
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            var urls: [URL] = []
            for (position, item) in contents.enumerated() {
                let renderer = ImageRenderer(content: ShareCardView(content: item))
                renderer.scale = 3
                renderer.proposedSize = ProposedViewSize(ShareCardView.canvasSize(for: item))
                guard let data = renderer.uiImage?.pngData() else {
                    export = .failed
                    return
                }
                let url = folder.appendingPathComponent(String(format: "goruldu-%02d-%@.png", position + 1, item.card.rawValue))
                try data.write(to: url, options: .atomic)
                urls.append(url)
            }
            export = urls.isEmpty ? .failed : .ready(urls)
        } catch {
            export = .failed
        }
    }

    private func save() {
        guard case .ready(let urls) = export, !urls.isEmpty else { return }
        saveState = .saving
        Task {
            let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
            guard status == .authorized || status == .limited else {
                saveState = .denied
                return
            }
            do {
                try await PHPhotoLibrary.shared().performChanges {
                    for url in urls {
                        PHAssetCreationRequest.forAsset().addResource(with: .photo, fileURL: url, options: nil)
                    }
                }
                saveState = .saved
            } catch {
                saveState = .failed
            }
        }
    }
}
