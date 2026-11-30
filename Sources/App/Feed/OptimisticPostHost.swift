import SwiftUI

private struct PostMutationStart {
    let index: Int
    let generation: UInt
    let remoteGeneration: UInt
}

/// The one optimistic-mutation engine shared by every post collection — the feed
/// timeline (`FeedPanelModel`) and the route lists (`PostList`). A conformer owns
/// its rows, in-flight ids, task handles, and lifecycle generation. The engine
/// updates the UI immediately, calls the remote action, then reconciles on success
/// or reverts on failure while the initiating host generation remains current.
///
/// Conformers supply the ownership storage, remote calls (`remoteSet*`/
/// `remoteDelete`), and an error sink; mutation behavior lives here once.
@MainActor
protocol OptimisticPostHost: AnyObject {
    var posts: [FeedPost] { get set }
    /// Ids with an in-flight mutation — also read by the timeline's load/merge so a
    /// background poll can't clobber a row mid-flight.
    var inFlight: Set<String> { get set }
    var mutationTasks: [String: Task<Void, Never>] { get set }
    var mutationGeneration: UInt { get set }
    var remoteMutationGeneration: UInt { get }

    func reportError(_ message: String)

    func remoteSetLiked(
        _ liked: Bool,
        on post: FeedPost,
        generation: UInt
    ) async throws -> FeedPost
    func remoteSetReposted(
        _ reposted: Bool,
        on post: FeedPost,
        generation: UInt
    ) async throws -> FeedPost
    func remoteSetBookmarked(
        _ bookmarked: Bool,
        on post: FeedPost,
        generation: UInt
    ) async throws -> FeedPost
    func remoteSetPinned(
        _ pinned: Bool,
        on post: FeedPost,
        generation: UInt
    ) async throws -> FeedPost
    func remoteDelete(_ post: FeedPost, generation: UInt) async throws
    /// Called once a post's mutation has finished, whatever the outcome.
    func mutationDidSettle(_ postID: String)
}

/// The optimistic like and repost rule, shared by post rows and notification rows:
/// flip the state and move the count with it, never below zero.
extension FeedPost {
    mutating func toggleLiked() {
        isLiked.toggle()
        likeCount = max(0, likeCount + (isLiked ? 1 : -1))
    }

    mutating func toggleReposted() {
        isReposted.toggle()
        repostCount = max(0, repostCount + (isReposted ? 1 : -1))
    }
}

extension OptimisticPostHost {
    var remoteMutationGeneration: UInt {
        mutationGeneration
    }

    func mutationDidSettle(_: String) {}

    func toggleLike(_ post: FeedPost) {
        Haptics.tap()
        mutate(
            post,
            optimistic: { $0.toggleLiked() },
            action: {
                try await self.remoteSetLiked($0.isLiked, on: $0, generation: $1)
            }
        )
    }

    func toggleRepost(_ post: FeedPost) {
        Haptics.tap()
        mutate(
            post,
            optimistic: { $0.toggleReposted() },
            action: {
                try await self.remoteSetReposted($0.isReposted, on: $0, generation: $1)
            }
        )
    }

    func setBookmarked(_ bookmarked: Bool, on post: FeedPost) {
        mutate(
            post,
            optimistic: { $0.isBookmarked = bookmarked },
            action: {
                try await self.remoteSetBookmarked(bookmarked, on: $0, generation: $1)
            }
        )
    }

    func setPinned(_ pinned: Bool, on post: FeedPost) {
        mutate(
            post,
            optimistic: { $0.isPinned = pinned },
            action: {
                try await self.remoteSetPinned(pinned, on: $0, generation: $1)
            }
        )
    }

    /// Optimistically remove a row, deleting it on the server and re-inserting it
    /// next to its old neighbors (with an error banner) if the delete fails.
    func delete(_ post: FeedPost) {
        guard let mutation = beginMutation(for: post.id) else { return }
        let index = mutation.index
        let previousID = index > 0 ? posts[index - 1].id : nil
        let removed = posts.remove(at: index)
        let nextID = index < posts.count ? posts[index].id : nil
        mutationTasks[post.id] = Task {
            do {
                try await remoteDelete(post, generation: mutation.remoteGeneration)
                if mutationGeneration == mutation.generation {
                    posts.removeAll { $0.nativeRef == post.nativeRef } // boosts of it
                }
            } catch is CancellationError {
                guard mutationGeneration == mutation.generation else { return }
                restoreDeletedPost(
                    removed,
                    at: index,
                    previousID: previousID,
                    nextID: nextID
                )
            } catch {
                guard mutationGeneration == mutation.generation else { return }
                restoreDeletedPost(
                    removed,
                    at: index,
                    previousID: previousID,
                    nextID: nextID
                )
                reportError(error.userMessage)
            }
            finishMutation(post.id, generation: mutation.generation)
        }
    }

    /// Show an edited post in every row of it, including boosts of it (which have
    /// their own ids), so a surface shows the edit without a reload. Each row
    /// counts as settled, so a load already under way won't put the old text back.
    func replace(_ post: FeedPost) {
        for index in posts.indices where posts[index].nativeRef == post.nativeRef {
            posts[index] = post.shown(as: posts[index])
            mutationDidSettle(posts[index].id)
        }
    }

    /// Flip the UI immediately, call the remote action, reconcile or revert on
    /// failure. Ignores a second mutation of the same post while one is in flight;
    /// reconciles only if a concurrent refresh hasn't already replaced the row.
    func mutate(
        _ post: FeedPost,
        optimistic: (inout FeedPost) -> Void,
        action: @escaping (FeedPost, UInt) async throws -> FeedPost
    ) {
        guard let mutation = beginMutation(for: post.id) else { return }
        let index = mutation.index
        let original = posts[index]
        var optimisticPost = original
        optimistic(&optimisticPost)
        posts[index] = optimisticPost
        mutationTasks[post.id] = Task {
            do {
                let updated = try await action(optimisticPost, mutation.remoteGeneration)
                guard mutationGeneration == mutation.generation else { return }
                if let index = posts.firstIndex(where: { $0.id == post.id }),
                   posts[index] == optimisticPost {
                    posts[index] = updated
                }
            } catch is CancellationError {
                guard mutationGeneration == mutation.generation else { return }
                restoreMutation(original, ifCurrent: optimisticPost)
            } catch {
                guard mutationGeneration == mutation.generation else { return }
                restoreMutation(original, ifCurrent: optimisticPost)
                reportError(error.userMessage)
            }
            finishMutation(post.id, generation: mutation.generation)
        }
    }

    /// End this host lifecycle without allowing cancellation-insensitive remote work
    /// to publish into the next lifecycle.
    func invalidateOptimisticMutations() {
        mutationGeneration += 1
        mutationTasks.values.forEach { $0.cancel() }
        mutationTasks.removeAll()
        inFlight.removeAll()
    }

    private func beginMutation(for postID: String) -> PostMutationStart? {
        guard !inFlight.contains(postID),
              let index = posts.firstIndex(where: { $0.id == postID }) else { return nil }
        inFlight.insert(postID)
        return PostMutationStart(
            index: index,
            generation: mutationGeneration,
            remoteGeneration: remoteMutationGeneration
        )
    }

    private func restoreMutation(_ original: FeedPost, ifCurrent optimisticPost: FeedPost) {
        if let index = posts.firstIndex(where: { $0.id == optimisticPost.id }),
           posts[index] == optimisticPost {
            posts[index] = original
        }
    }

    private func finishMutation(_ postID: String, generation: UInt) {
        guard mutationGeneration == generation else { return }
        inFlight.remove(postID)
        mutationTasks[postID] = nil
        mutationDidSettle(postID)
    }

    private func restoreDeletedPost(
        _ post: FeedPost,
        at index: Int,
        previousID: String?,
        nextID: String?
    ) {
        guard !posts.contains(where: { $0.id == post.id }) else { return }
        if let previousID,
           let previousIndex = posts.firstIndex(where: { $0.id == previousID }) {
            posts.insert(post, at: previousIndex + 1)
        } else if let nextID,
                  let nextIndex = posts.firstIndex(where: { $0.id == nextID }) {
            posts.insert(post, at: nextIndex)
        } else {
            posts.insert(post, at: min(index, posts.count))
        }
    }
}
