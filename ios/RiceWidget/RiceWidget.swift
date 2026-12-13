import WidgetKit
import SwiftUI

private let appGroupId = "group.com.chia.riceJourney"

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(), imagePath: nil, contextName: "placeholder", refreshId: nil)
    }

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> ()) {
        let userDefaults = UserDefaults(suiteName: appGroupId)
        let imagePath = userDefaults?.string(forKey: "scenery_image")
        let entry = SimpleEntry(date: Date(), imagePath: imagePath, contextName: context.isPreview ? "preview" : "snapshot", refreshId: nil)
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
        let userDefaults = UserDefaults(suiteName: appGroupId)
        var entries: [SimpleEntry] = []
        
        if let manifestString = userDefaults?.string(forKey: "timeline_manifest"),
           let data = manifestString.data(using: .utf8) {
            do {
                let manifest = try JSONDecoder().decode([TimelineManifestEntry].self, from: data)
                let refreshId = UUID().uuidString
                
                for item in manifest {
                    // time is in milliseconds since epoch
                    let date = Date(timeIntervalSince1970: TimeInterval(item.time) / 1000.0)
                    let entry = SimpleEntry(
                        date: date,
                        imagePath: item.imagePath,
                        contextName: "timeline",
                        refreshId: refreshId
                    )
                    entries.append(entry)
                }
            } catch {
                print("Failed to decode timeline manifest: \(error)")
            }
        }
        
        // Fallback如果解析失敗或剛更新完還沒有 manifest
        if entries.isEmpty {
            let imagePath = userDefaults?.string(forKey: "scenery_image")
            let entry = SimpleEntry(
                date: Date(),
                imagePath: imagePath,
                contextName: "timeline_fallback",
                refreshId: UUID().uuidString
            )
            entries.append(entry)
        }
        
        // 使用 .atEnd：當這批預測截圖（未來幾小時）用完後，再請系統喚醒我們
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

struct TimelineManifestEntry: Codable {
    let time: Int
    let imagePath: String
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let imagePath: String?
    let contextName: String
    let refreshId: String? // 用於 Cache Busting
}

struct RiceWidgetEntryView: View {
    var entry: Provider.Entry
    @Environment(\.widgetFamily) var family

    var resolvedImagePath: String? {
        guard let originalPath = entry.imagePath else { return nil }
        
        guard let containerURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupId) else {
            return originalPath
        }
        
        let url = URL(fileURLWithPath: originalPath)
        let actualURL = containerURL
            .appendingPathComponent("home_widget")
            .appendingPathComponent(url.lastPathComponent)
            
        if FileManager.default.fileExists(atPath: actualURL.path) {
            return actualURL.path
        }
        
        if FileManager.default.fileExists(atPath: originalPath) {
            return originalPath
        }
        
        return originalPath
    }

    var uiImage: UIImage? {
        guard let path = resolvedImagePath else { return nil }
        return UIImage(contentsOfFile: path)
    }

    @ViewBuilder
    var content: some View {
        ZStack {
            if let image = uiImage {
                sceneryImage(image)
                    .aspectRatio(contentMode: .fill)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipped()
            } else {
                VStack(spacing: 6) {
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 24))

                    Text("生長中...")
                        .font(.system(size: 14))
                }
                .foregroundColor(
                    Color(
                        red: 212 / 255,
                        green: 175 / 255,
                        blue: 55 / 255
                    )
                )
                .unredacted()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    @ViewBuilder
    private func sceneryImage(_ image: UIImage) -> some View {
        let scenery = Image(uiImage: image).resizable()
        if #available(iOS 18.0, *) {
            scenery.widgetAccentedRenderingMode(.desaturated)
        } else {
            scenery
        }
    }
    
    func getFileSize(path: String) -> UInt64 {
        do {
            let attr = try FileManager.default.attributesOfItem(atPath: path)
            return attr[.size] as? UInt64 ?? 0
        } catch {
            return 0
        }
    }
    
    var body: some View {
        if #available(iOS 17.0, *) {
            content
                .containerBackground(
                    Color.black,
                    for: .widget
                )
        } else {
            content.background(Color.black)
        }
    }
}

struct RiceWidget: Widget {
    let kind: String = "RiceWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(
            kind: kind,
            provider: Provider()
        ) { entry in
            RiceWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("粒粒農事")
        .description("在桌面靜靜陪伴您的稻田。")
        .supportedFamilies([
            .systemSmall,
            .systemMedium
        ])
        .contentMarginsDisabledIfAvailable()
    }
}

extension WidgetConfiguration {
    func contentMarginsDisabledIfAvailable()
        -> some WidgetConfiguration {
        if #available(iOS 15.0, *) {
            return self.contentMarginsDisabled()
        } else {
            return self
        }
    }
}
