import SwiftUI

// Helpers shared by the compose column and the feed action sheets
// (reply/edit/quote/report), so limits, timing, and editor chrome stay in sync.

/// Warn (orange) once within this many graphemes of the limit.
private let counterWarnWithin = 20

/// Character-counter color shared by every composer surface: red over the
/// limit, orange when close, secondary otherwise.
func counterColor(count: Int, limit: Int) -> Color {
    if count > limit {
        return .red
    }
    if count >= limit - counterWarnWithin {
        return .orange
    }
    return .secondary
}

/// The action sheets' "count/limit" caption, colored by `counterColor` and read by
/// VoiceOver the way the composer's counter is ("12 of 500 characters").
struct CharacterCounter: View {
    let count: Int
    let limit: Int

    var body: some View {
        Text("\(count)/\(limit)")
            .font(.caption.monospacedDigit())
            .foregroundStyle(counterColor(count: count, limit: limit))
            .accessibilityLabel("\(count) of \(limit) characters")
    }
}

/// The bordered text editor used by the action sheets: a text-background card
/// surface and an optional placeholder shown while empty.
struct SheetTextEditor: View {
    @Binding var text: String
    let minHeight: CGFloat
    var placeholder: String?
    var onImages: (([NSItemProvider]) -> Void)?

    var body: some View {
        PlainTextEditor(text: $text, onImages: onImages)
            .frame(minHeight: minHeight)
            .padding(8)
            .cardSurface(corner: Theme.insetCorner)
            .overlay(alignment: .topLeading) {
                if let placeholder, text.isEmpty {
                    Text(placeholder)
                        .font(Theme.content).foregroundStyle(.tertiary)
                        .padding(.horizontal, 13).padding(.vertical, 15)
                        .allowsHitTesting(false)
                }
            }
    }
}

/// Holds the sheet open briefly so the success state registers, then dismisses.
/// The single home of the 800ms sent-flash every action sheet uses.
@MainActor
func flashSentThenClose(onClose: () -> Void) async {
    try? await Task.sleep(nanoseconds: 800_000_000)
    onClose()
}

/// The shared submit flow for action sheets: mark sending, run the operation,
/// flash the success state, then dismiss. On failure the error lands in
/// `errorMessage` and the sheet stays open for another attempt.
@MainActor
func submitSheet(isSending: Binding<Bool>, sent: Binding<Bool>, errorMessage: Binding<String?>,
                 onClose: @escaping () -> Void, operation: @escaping () async throws -> Void) {
    isSending.wrappedValue = true
    errorMessage.wrappedValue = nil
    Task {
        defer { isSending.wrappedValue = false }
        do {
            try await operation()
            sent.wrappedValue = true
            await flashSentThenClose(onClose: onClose)
        } catch {
            errorMessage.wrappedValue = error.userMessage
        }
    }
}

/// Publishing feedback with a subject label supplied by the composer or reply.
@MainActor
@ViewBuilder
func validationFeedback(
    issues: [ValidationIssue]?,
    error: String?,
    subject: @escaping (_ postIndex: Int) -> String
) -> some View {
    if let issues, !issues.isEmpty {
        VStack(alignment: .leading, spacing: 3) {
            ForEach(Array(issues.enumerated()), id: \.offset) { _, issue in
                Text(validationMessage(issue, subject: subject))
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
    }
    if let error {
        Text(error).font(.caption).foregroundStyle(.red)
    }
}

private func validationMessage(_ issue: ValidationIssue, subject: (_ postIndex: Int) -> String) -> String {
    switch issue {
    case let .empty(postIndex):
        "\(subject(postIndex)) is empty."
    case let .tooLong(postIndex, target, count, limit):
        "\(subject(postIndex)) is too long for \(target.displayName): \(count)/\(limit)."
    case let .tooLongBytes(postIndex, target, count, limit):
        "\(subject(postIndex)) is too long for \(target.displayName): \(count)/\(limit) bytes."
    case let .tooManyImages(postIndex, target, count, limit):
        "\(subject(postIndex)) has too many images for \(target.displayName): \(count)/\(limit)."
    case let .altTextTooLong(postIndex, imageIndex, target, count, limit):
        "\(subject(postIndex)) image \(imageIndex + 1) alt text is too long for "
            + "\(target.displayName): \(count)/\(limit)."
    }
}
