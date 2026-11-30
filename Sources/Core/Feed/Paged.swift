import Foundation

/// Fetch up to ~`target` items by following a cursor a few pages deep, stopping at
/// `maxPages`, an empty page, or a nil next cursor. Generic over the cursor type so
/// both platforms share one loop: Mastodon passes a `PagedInfo?` cursor, Bluesky a
/// `String?`. Each `fetch` returns its page plus the cursor for the next one.
func paged<Item, Cursor>(
    target: Int,
    maxPages: Int,
    onPage: ([Item]) async throws -> Void = { _ in },
    _ fetch: (Cursor?) async throws -> (items: [Item], cursor: Cursor?)
) async throws -> [Item] {
    var collected: [Item] = []
    var cursor: Cursor?
    for _ in 0 ..< maxPages {
        try Task.checkCancellation()
        let (items, next) = try await fetch(cursor)
        try Task.checkCancellation()
        collected += items
        try await onPage(collected)
        guard collected.count < target, !items.isEmpty, let next else { break }
        cursor = next
    }
    return collected
}

/// Traversal budget for likes, reposts, followers, and following lists.
func pagedPeople<Item, Cursor>(
    _ fetch: (Cursor?) async throws -> (items: [Item], cursor: Cursor?)
) async throws -> [Item] {
    try await paged(target: 200, maxPages: 3, fetch)
}

/// Publishes each accumulated home page in feed order. Other feeds have their own loaders.
func pagedHomeFeed<Item, Cursor>(
    target: Int,
    for kind: FeedKind,
    includeHistory: Bool,
    onPage: ([FeedPost]) async -> Void,
    mapPost: (Item) -> FeedPost?,
    _ fetch: (Cursor?) async throws -> (items: [Item], cursor: Cursor?)
) async throws -> [FeedPost] {
    guard kind == .home else { return [] }
    let items = try await paged(target: target, maxPages: includeHistory ? 2 : 1, onPage: { items in
        await onPage(items.compactMap(mapPost))
    }, fetch)
    return items.compactMap(mapPost)
}
