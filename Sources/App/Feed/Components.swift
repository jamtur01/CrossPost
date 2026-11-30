import SwiftUI

/// A centered icon + message, used for empty and error states across the app so
/// they stay consistent. `fills` centers it in a full pane; otherwise it sits at
/// its natural height (for use inside a scrolling list).
struct EmptyStateView: View {
    let text: String
    var systemImage = "tray"
    var fills = true
    /// When set, a "Try Again" button is shown — used for error states.
    var retry: (() -> Void)?

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: systemImage).font(.largeTitle).foregroundStyle(.secondary)
            Text(text).font(.callout).foregroundStyle(.secondary).multilineTextAlignment(.center)
            if let retry {
                Button("Try Again", action: retry)
                    .buttonStyle(.bordered).controlSize(.small)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: fills ? .infinity : nil)
        .padding(fills ? 16 : 0)
        .padding(.vertical, fills ? 0 : 40)
    }
}

/// A failed-fetch state with a retry button, in the shared visual language.
struct ErrorStateView: View {
    let message: String
    var fills = true
    let retry: () -> Void

    var body: some View {
        EmptyStateView(text: message, systemImage: "exclamationmark.triangle",
                       fills: fills, retry: retry)
    }
}

/// A subtle fill that appears on hover, for clickable list rows so they read as
/// interactive like the timeline rows do.
private struct HoverHighlight: ViewModifier {
    @State private var hovering = false
    func body(content: Content) -> some View {
        content
            .background(hovering ? Theme.hoverFill : .clear)
            .onHover { hovering = $0 }
    }
}

extension View {
    func hoverHighlight() -> some View {
        modifier(HoverHighlight())
    }
}

/// A static highlight over placeholder content. Loading views must not install
/// perpetual animations: one unresolved image would otherwise drive the entire
/// window's SwiftUI layout and AppKit tracking-area passes continuously.
private struct LoadingSheen: ViewModifier {
    func body(content: Content) -> some View {
        content
            .overlay(
                LinearGradient(
                    colors: [.clear, Theme.placeholderFill, .clear],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .clipped()
    }
}

extension View {
    /// Static loading highlight for placeholder surfaces.
    func loadingSheen() -> some View {
        modifier(LoadingSheen())
    }
}

/// A circular avatar with the shared placeholder + ring, used everywhere an
/// account image appears so sizing and the hairline ring stay consistent.
struct AvatarView: View {
    let url: URL?
    var size: CGFloat
    var ring = true

    var body: some View {
        CachedAsyncImage(
            url: url,
            representation: .avatar,
            targetSize: CGSize(width: size * 2, height: size * 2)
        ) { phase in
            avatarContent(phase)
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .overlay {
            if ring {
                Circle().strokeBorder(Theme.avatarRing, lineWidth: 0.5)
            }
        }
    }

    @ViewBuilder
    private func avatarContent(_ phase: CachedAsyncImagePhase) -> some View {
        switch phase {
        case let .success(image):
            image.resizable().scaledToFill()
        case .loading:
            Circle().fill(Theme.placeholderFill).loadingSheen()
        case .failure:
            Circle().fill(Theme.placeholderFill)
                .overlay { Image(systemName: "person.crop.circle.badge.exclamationmark") }
        case .unavailable:
            Circle().fill(Theme.placeholderFill)
        }
    }
}

/// A placeholder post row shown while a feed's first page loads — an avatar,
/// two name lines, and body lines with a static highlight. Reads as content
/// arriving rather than an empty pane behind a lone spinner.
struct SkeletonRow: View {
    var body: some View {
        HStack(alignment: .top, spacing: Theme.gutter) {
            Circle()
                .fill(Theme.placeholderFill)
                .frame(width: Theme.timelineAvatar, height: Theme.timelineAvatar)
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    bar(width: 120, height: 11)
                    bar(width: 70, height: 11)
                }
                bar(width: .infinity, height: 10)
                bar(width: .infinity, height: 10)
                bar(width: 180, height: 10)
            }
        }
        .padding(.horizontal, Theme.timelineRowPaddingH)
        .padding(.vertical, Theme.timelineRowPaddingV)
        .loadingSheen()
        .accessibilityHidden(true)
    }

    private func bar(width: CGFloat, height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: Theme.skeletonCorner, style: .continuous)
            .fill(Theme.placeholderFill)
            .frame(maxWidth: width == .infinity ? .infinity : nil)
            .frame(width: width == .infinity ? nil : width, height: height)
    }
}

extension EnvironmentValues {
    @Entry var relativeTimestampNow: Date = .init()
}

/// Relative timestamps in the compact style of native Mac social clients: "now",
/// "5m", "13h", "3d", then a short date ("Oct 12"), with the year once it is not the
/// current year. Units and dates come from Foundation, so they follow the locale.
/// Future dates (clock skew) read as "now".
@MainActor
struct RelativeTimestampFormat {
    static let current = RelativeTimestampFormat(locale: .autoupdatingCurrent, calendar: .autoupdatingCurrent)

    private enum Age {
        case now
        case minutes(Int)
        case hours(Int)
        case days(Int)
        case older
    }

    let locale: Locale
    let calendar: Calendar
    /// Named style, used only for "now".
    private let nowFormatter: RelativeDateTimeFormatter
    /// Numeric style for elapsed units. Named style would say "yesterday" for any
    /// 24–48 hour interval, even one that spans two calendar days.
    private let spokenFormatter: RelativeDateTimeFormatter

    init(locale: Locale, calendar: Calendar) {
        self.locale = locale
        self.calendar = calendar
        nowFormatter = Self.formatter(.named, locale: locale, calendar: calendar)
        spokenFormatter = Self.formatter(.numeric, locale: locale, calendar: calendar)
    }

    private static func formatter(_ style: RelativeDateTimeFormatter.DateTimeStyle,
                                  locale: Locale, calendar: Calendar) -> RelativeDateTimeFormatter {
        let formatter = RelativeDateTimeFormatter()
        formatter.dateTimeStyle = style
        formatter.unitsStyle = .full
        formatter.locale = locale
        formatter.calendar = calendar
        return formatter
    }

    /// The visible label: "now", "5m", "13h", "3d", "Oct 12", or "Oct 12, 2025".
    func compact(_ date: Date, relativeTo now: Date) -> String {
        switch Self.age(of: date, relativeTo: now) {
        case .now: nowFormatter.localizedString(from: DateComponents(second: 0))
        case let .minutes(count): units(count * 60, .minutes)
        case let .hours(count): units(count * 3600, .hours)
        case let .days(count): units(count * 86400, .days)
        case .older: shortDate(date, relativeTo: now)
        }
    }

    /// The accessibility label: "now", "13 hours ago", "1 day ago", or the long date.
    func spoken(_ date: Date, relativeTo now: Date) -> String {
        switch Self.age(of: date, relativeTo: now) {
        case .now: nowFormatter.localizedString(from: DateComponents(second: 0))
        case let .minutes(count): spokenFormatter.localizedString(from: DateComponents(minute: -count))
        case let .hours(count): spokenFormatter.localizedString(from: DateComponents(hour: -count))
        case let .days(count): spokenFormatter.localizedString(from: DateComponents(day: -count))
        case .older: date.formatted(dateStyle.year().month(.wide).day())
        }
    }

    /// The tooltip: the full date and time.
    func full(_ date: Date) -> String {
        date.formatted(Date.FormatStyle(
            date: .long, time: .shortened, locale: locale, calendar: calendar, timeZone: calendar.timeZone
        ))
    }

    private var dateStyle: Date.FormatStyle {
        Date.FormatStyle(locale: locale, calendar: calendar, timeZone: calendar.timeZone)
    }

    private func units(_ seconds: Int, _ unit: Duration.UnitsFormatStyle.Unit) -> String {
        Duration.seconds(seconds).formatted(
            .units(allowed: [unit], width: .narrow, fractionalPart: .hide(rounded: .down)).locale(locale)
        )
    }

    private func shortDate(_ date: Date, relativeTo now: Date) -> String {
        let sameYear = calendar.isDate(date, equalTo: now, toGranularity: .year)
        let style = dateStyle.month(.abbreviated).day()
        return date.formatted(sameYear ? style : style.year())
    }

    private static func age(of date: Date, relativeTo now: Date) -> Age {
        let seconds = Int(now.timeIntervalSince(date))
        switch seconds {
        case ..<60: return .now
        case ..<3600: return .minutes(seconds / 60)
        case ..<86400: return .hours(seconds / 3600)
        case ..<(7 * 86400): return .days(seconds / 86400)
        default: return .older
        }
    }
}

private struct RelativeTimestampView: View {
    let date: Date
    let font: Font
    @Environment(\.relativeTimestampNow) private var now

    var body: some View {
        let format = RelativeTimestampFormat.current
        Text(format.compact(date, relativeTo: now))
            .font(font).foregroundStyle(.secondary).fixedSize()
            .help(format.full(date))
            .accessibilityLabel(format.spoken(date, relativeTo: now))
    }
}

/// A compact relative timestamp ("5m", "13h", "Oct 12") driven by MainView's
/// shared clock so long-lived rows stay current without creating row timers.
func relativeTimestamp(_ date: Date, font: Font = Theme.meta) -> some View {
    RelativeTimestampView(date: date, font: font)
}

/// An unread-count pill in the system style: red, bold white text, circular for a
/// single digit and capsule for more, capped at "99+". Matches the dock badge.
struct UnreadBadge: View {
    let count: Int

    var body: some View {
        if count > 0 {
            Text(count > 99 ? "99+" : "\(count)")
                .font(.system(size: 10, weight: .bold))
                .monospacedDigit()
                .foregroundStyle(.white)
                .padding(.horizontal, 5)
                .frame(minWidth: 16, minHeight: 16)
                .background(Capsule().fill(.red))
        }
    }
}

extension View {
    /// A `.bar`-material strip with a hairline `Divider` on one edge — the shared
    /// look of every column header/footer. Padding stays at the call site since it
    /// genuinely varies per header.
    func barSurface(divider edge: Alignment = .bottom) -> some View {
        background(.bar).overlay(alignment: edge) { Divider() }
    }
}

/// Keep the menu secondary and aligned with the column title above it.
@MainActor
func columnSubtitleMenu(_ title: String, @ViewBuilder content: () -> some View) -> some View {
    Menu(content: content) {
        HStack(spacing: 3) {
            Text(title).lineLimit(1)
            Image(systemName: "chevron.down")
                .font(.system(size: 9, weight: .semibold))
        }
        .font(Theme.columnSubtitle)
        .foregroundStyle(.secondary)
        .contentShape(Rectangle())
    }
    .menuStyle(.button)
    .buttonStyle(.plain)
    .menuIndicator(.hidden)
    .fixedSize()
}

/// The ellipsis menu in a column header, with the same hit target as its buttons.
@MainActor
func columnOverflowMenu(@ViewBuilder content: () -> some View) -> some View {
    Menu(content: content) {
        Image(systemName: "ellipsis")
            .font(.system(size: 13, weight: .medium))
            .frame(width: 28, height: 28)
            .contentShape(Rectangle())
    }
    .menuStyle(.borderlessButton)
    .menuIndicator(.hidden)
    .fixedSize()
    .foregroundStyle(.secondary)
}

/// The trailing state row inside a loading list: a spinner while loading, a
/// retryable error when a load failed (below any rows already shown, for a list
/// that pages), or an empty-state once loaded and still empty. Shared by the
/// account and saved-post lists. (Thread/profile keep their own.)
@ViewBuilder
@MainActor
func listLoadFooter(
    loading: Bool,
    loadError: String?,
    isEmpty: Bool,
    emptyState: (text: String, image: String),
    retry: @escaping () -> Void
) -> some View {
    if loading {
        ProgressView().controlSize(.small)
            .frame(maxWidth: .infinity).padding(.vertical, 24)
    } else if let loadError {
        ErrorStateView(message: loadError, fills: false, retry: retry)
    } else if isEmpty {
        EmptyStateView(text: emptyState.text, systemImage: emptyState.image, fills: false)
    }
}
