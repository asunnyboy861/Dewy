import WidgetKit
import SwiftUI

@main
struct DewyWidgetBundle: WidgetBundle {
    var body: some Widget {
        DewyWidget()
    }
}

struct DewyWidget: Widget {
    let kind: String = "DewyWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: DewyProvider()) { entry in
            DewyWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Dewy")
        .description("See which plants need watering at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
