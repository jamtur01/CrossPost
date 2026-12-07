# Changelog

All notable changes to CrossPost are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.6.3] - 2026-12-07

### Changed

- Switch between Home, Notifications, and Messages with compact buttons at the
  top of each feed. The bell keeps its unread count.
- Switch between editing a draft and previewing it for each selected network
  directly from the composer header.

## [0.6.2] - 2026-11-30

### Changed

- Shared more of the code behind feed paging, post and profile actions, and
  thread publishing across Mastodon and Bluesky.
- Consolidated composer and reply validation, feed styling, and visible and
  VoiceOver timestamp formatting.

## [0.6.1] - 2026-11-27

### Fixed

- **Recent Posts** refreshes reply, repost, and like counts every minute while
  the list is visible.

## [0.6.0] - 2026-11-01

### Added

- When new posts arrive above you while you're scrolled down a Home timeline, a
  "N new posts" pill appears under the column header. Clicking it scrolls to the
  top; it also clears when you scroll up past the new posts or refresh. The
  posts you're reading stay where they are, and VoiceOver announces the pill
  when it appears. At the top of the timeline, new posts simply appear.
- Mastodon posts with a content warning are collapsed behind the warning until
  you click **Show post**. Sensitive images and videos are blurred until
  clicked, and can be covered again. What you reveal stays revealed while the
  app is open, across scrolling and threads, and is never saved. A quoted post
  keeps its own warning and sensitive media covers inside the quote, a
  notification's post preview stays behind its warning, and a sensitive post's
  link preview image is covered with its media.
- Bluesky posts and quotes with labels are covered the same way. A moderator's
  warning label collapses the post behind "Content warning", a hide label behind
  "Hidden by moderators" (CrossPost shows these posts rather than dropping
  them), and porn, sexual, and graphic media labels, including the author's own,
  blur the media. CrossPost applies Bluesky's default label settings, not your
  Bluesky moderation preferences, and doesn't read labels on accounts.
- **Recent Posts** in the empty composer lists your last 50 CrossPost sends with
  each network's reply, repost, and like counts; clicking a network's counts
  opens that copy's thread. Only the signed-in accounts' posts are listed;
  Bluesky posts are matched by account DID, so they stay after a handle change. A
  thread that stopped partway shows how many of its posts each network has
  (for example "1 of 4 posts"). If the history file can't be read (such as one
  saved by an earlier build), the composer says so and leaves the file as it is;
  **Start New History** keeps it under a new name and starts recording again.
- Keyboard navigation in Home, notifications, threads, profiles, saved posts,
  search results, and messages. Click a row or press Esc in the composer to give
  a list the keyboard; ↓/J and ↑/K move between items, Space and ⇧Space page,
  Return opens the thread, profile, or conversation, and Esc goes back. R, L,
  and B reply to, like, and boost or repost the focused post. ← and → move to
  the Mastodon and Bluesky columns, each keeping its place, and **File › New
  Post** (⌘N) shows the composer with the caret in it. On a notification,
  Return opens its post (or the profile, for a follow). In Search, Esc in the
  field moves to the results; in a conversation, Return moves to the message
  field and Esc moves back. The **Post** menu lists the keys.
- **Help › Keyboard Shortcuts** (⌘/) opens a window listing every shortcut,
  grouped by where it works. Esc or ⌘W closes it.
- Notification rows that show a post have a **Bookmark** button after Like,
  drawn like the one in the post action bar.

### Changed

- Link and quote cards, content warnings, and the text fields in the reply,
  quote, edit, and report sheets share one surface style: a rounded fill with
  the same thin border as the composer's post cards.
- Each column's header leads with the network's glyph and name, with the
  Home / Notifications / Messages menu beneath it, so the two columns no longer
  both read "Home".
- Feed timestamps are compact ("now", "5m", "13h", "3d", then a short date).
  The full date and time is in the tooltip, and VoiceOver reads the elapsed
  time.
- **New Draft…** moved into a **…** menu in the composer header, which keeps
  the header on one line in a narrow composer.
- The keyboard focus ring on the focused post uses your accent color at full
  strength (a little deeper in light mode), so it stands out on the white feed.
- The Bookmarks and Likes lists load older posts as you scroll to the end,
  until the network has no more, instead of stopping at the newest 80. A page
  that fails to load keeps the posts already shown and offers **Try Again** at
  the end of the list.
- Columns no longer reserve a blank strip for the scroll bar when macOS is set
  to always show scroll bars. Posts and dividers reach the column edge, and the
  scroll bar appears over them while you scroll.
- The composer's destinations are a flat footer under the last post instead of
  a separate card: each network's toggle sits beside its audience, and **Post**
  is a regular-size button at the trailing edge (still ⌘↩).
- Each post's counter shows every selected network against its own limit, for
  example "0/500 Mastodon · 0/300 Bluesky", and colors each one by its own
  room left. With only Mastodon selected it shows only Mastodon's limit.
- The empty editor says where the post goes ("Write once for Mastodon and
  Bluesky") instead of "What's on your mind?".
- The Edit / Mastodon / Bluesky preview moved from a segmented control to a
  menu under the **New Post** title, so the title no longer drops out at the
  composer's narrowest width.
- **Recent Posts** is a plain list divided by hairlines instead of a card.
- After a send, **Recent Posts** re-reads each network's counts on its own
  after 15 seconds and again after two minutes, so "Just posted" changes to
  the post's counts without **Refresh All**.
- Deleting a post now asks for confirmation, naming the network it is deleted
  from.
- The action bar's trailing button is now **Bookmark** (filled when the post is
  bookmarked) instead of **Open in Browser**, which stays in the post's **…**
  menu. Bookmark is no longer in that menu.
- "In reply to" is drawn in secondary gray like the "boosted" line, and shows
  the network color on hover, so it no longer outweighs the author's name.
- A liked or reposted action draws its symbol in a heavier weight, so the
  engaged state no longer relies on color alone.
- Links, mentions, and other network-colored text use a deeper shade of the
  network color in light mode and a lighter one in dark mode, so they reach
  4.5:1 contrast. Your own DM bubbles and Follow buttons keep the deeper shade
  under their white text.
- Liked and reposted counts use a deeper pink and green in light mode, where
  the system colors were hard to read on white.
- Liking or reposting from a notification row gives the same trackpad haptic
  tick as in a post row.
- The Like, Repost, and Bookmark buttons' tooltips name what a click does next,
  in post and notification rows: Like / Unlike, Boost / Undo Boost on Mastodon,
  Repost / Undo Repost on Bluesky, Bookmark / Remove Bookmark. The Post menu uses
  the same Like and Repost titles. VoiceOver reads a stable name (Like, Boost or
  Repost, Bookmark) with an On or Off value in both kinds of row.

### Fixed

- VoiceOver read posts from two days ago as "yesterday".
- VoiceOver read the reply, quote, and edit sheets' character counters as a bare
  "23/500". They now read "23 of 500 characters", like the composer's.
- The reply sheet's Add image button had no VoiceOver label and a small click
  target. It now matches the composer's: labeled "Add image", 28 × 28 points.
- Your own short messages in a conversation sat at the leading edge instead of
  the trailing side.
- The Bookmarks list on Bluesky was always empty. It now shows your Bluesky
  bookmarks; bookmarks of deleted posts are left out.
- Bluesky gallery embeds show their images.
- When the home timeline or the Messages list failed to load, the error had no
  way to retry. Both now offer **Try Again**.
- In narrow columns, like and repost counts wrapped onto several lines. They
  now stay on one line, and the action bar tightens its spacing to fit.
- The row hover highlight, the composer's image drop highlight, the image
  viewer, and a conversation's scroll to its newest message now respect
  Reduce Motion.

## [0.5.1] - 2026-10-27

### Added

- Automatic updates with Sparkle. CrossPost checks this repository's GitHub
  releases for new versions, and **CrossPost → Check for Updates…** checks on
  demand. Versions before this one have no updater, so this release must be
  installed by hand.
- A follow request to a locked Mastodon account shows as **Requested**; clicking
  it withdraws the request.

### Changed

- Mastodon posts with polls can no longer be edited from CrossPost, because
  Mastodon deletes the poll and its votes on any edit that leaves it out.

### Fixed

- Bluesky posts with photos failed with "That image is too large to upload",
  leaving the earlier posts of a thread published. Images are now compressed
  under the 1 MB limit the Bluesky library enforces.
- Each Bluesky sign-in left a copy of the app password and a refresh token in
  the login Keychain. Session tokens are now kept in memory only.
- If an edit failed to load the post's text, saving could erase the post's text
  and content warning.
- Incoming Mastodon messages now refresh the Messages list live. The 0.5.0 fix
  listened on a stream that never carries messages.
- Opening a Bluesky conversation now marks it read on Bluesky, so the unread dot
  no longer comes back.
- A refresh that started before a delete, like, or edit finished could bring
  the deleted post back or undo the change, which on Bluesky could like a post
  twice.
- Likes and reposts made from a notification were forgotten when the row
  scrolled away.
- Deleting a post from a thread, profile, or search left it, and any boosts of
  it, in the timeline.
- Following a locked Mastodon account added one to its follower count on every
  click.
- Notifications for likes and reposts made through your repost on Bluesky showed
  no post.
- Mastodon posting no longer fails when the server's instance information can't
  be read.
- A rare race when the first images loaded could show one image in place of
  another.
- Check for Updates is disabled while an update check is already running.
- Images dropped or pasted onto the post text were inserted as a file path
  instead of being attached. They now attach and preview, in replies too.
- Editing a post no longer scrolls the timeline to the top, and the edit now
  shows on boosts of the post as well.
- Mastodon quote posts no longer repeat the quoted link as an "RE:" line above
  the quote.
- The Mastodon notification badge now works on servers older than 4.3.
- Long animated GIFs now play instead of showing a still image.
- Escape closes the image viewer even while the composer has focus, and the
  viewer has a Close button.
- VoiceOver labels for icon-only buttons, and mention and pairing results can
  be chosen without a pointer.

## [0.5.0] - 2026-10-26

### Added

- Mention autocomplete in the composer: typing `@` searches Mastodon and
  Bluesky together, and the chosen person is mentioned in each network's own
  format (`@user@instance` on Mastodon, `@handle` on Bluesky). A preview shows
  exactly what each network will receive, and a person's two accounts can be
  paired by hand when search doesn't match them.
- Mastodon direct messages in the Messages tab: conversations show as chat
  threads, and replies go to everyone in the conversation. A message that
  @mentions someone outside the conversation is refused, because Mastodon
  would deliver it to them too.
- New conversations can be started from a profile's Message button or the
  compose button in the Messages header, on both Mastodon and Bluesky.

### Changed

- CrossPost now requires macOS 15 (Sequoia) or later.

### Fixed

- Clicking a post's text opens the post, instead of only the space around it.
- The pointer shows a pointing hand over links, cards, authors, and reply lines.
- Incoming Mastodon messages refresh the Messages list while the live stream is
  connected.

## [0.4.22] - 2026-10-05

### Added

- Mastodon custom emoji (such as `:verified:`) render as images in display
  names, post text, quotes, profiles, and notifications.

### Changed

- Home, Notifications, and Messages retain loaded content when switching tabs
  and refresh it in the background.
- Feeds and conversation lists display the first page before older history
  finishes loading, and refreshes retain that history.
- Bluesky notifications appear before related post previews finish loading.
  Recently loaded previews and follow states are reused to reduce requests.
- Mastodon live updates refresh only affected content and group bursts of events
  into one-second refresh windows.
- Credential availability checks use cached state instead of reading Keychain
  during tab switches and refreshes.

### Fixed

- Sending a message preserves older cached conversations, and canceled Mastodon
  subscriptions close their connections without disconnecting newer subscriptions.
- Successful-post confirmations and per-network counts clear after five seconds,
  while failed-post details and thread retry progress remain available.
- Image preparation and validation inherit cancellation before background work
  starts, closing a race when cancelling replies or posts.
- The post editor takes keyboard focus when the composer or a reply, quote, or
  edit sheet opens, instead of the New draft button showing a focus ring when
  keyboard navigation is on.
- Boosted replies show who boosted them above the reply line, and Bluesky
  reposts say "reposted" rather than "boosted".
- Reply lines name the account being replied to when the network provides it.
- Composer audience rows align, and the Mastodon visibility menu shows its
  dropdown arrow and accent color.

## [0.4.21] - 2026-09-11

### Added

- Active drafts now recover across quits, including text, images, alt text,
  audiences, destinations, and partial thread progress.
- Settings now offers Standard, Larger, and Largest reading text sizes.
- Failed images offer Retry and Open original actions.

### Changed

- Publishing controls group destinations, per-network audiences, and outcomes
  together. Mastodon visibility is clearly separate from Bluesky's public audience.
- The composer can be hidden and shown with Shift-Command-C while preserving the
  draft, and its audience controls stay legible at narrow widths.
- Account setup now shows verification status for each network and explains
  Bluesky app-password access for direct messages.
- Feed navigation uses native navigation stacks, keeps network names visible,
  and provides larger controls with stronger metadata contrast.

### Fixed

- Edits made during posting survive a successful send. Recovered partial threads
  retry only unsent posts, and interrupted sends require checking profiles before
  starting a new draft to avoid duplicate posts.
- Own profiles hide follow, mute, and block controls, and notifications filter
  out self-generated activity.

## [0.4.20] - 2026-08-03

### Fixed

- Feed and media loading placeholders no longer run perpetual animations that
  kept the app consuming CPU while idle or minimized.

## [0.4.19] - 2026-08-03

### Changed

- Remote images now use a shared, bounded, downsampled cache; concurrent requests
  are coalesced, attachment thumbnails are prepared off the main thread, and
  animated images are decoded within display-sized limits.
- Videos and animated media pause when their window is not visible, feed refresh
  bursts are coalesced, and unchanged snapshots are no longer republished.
- Long conversations reveal replies in bounded groups instead of rendering the
  entire thread at once.
- CrossPost now keeps one primary feed window so duplicate windows cannot run
  competing polling and streaming sessions.

### Fixed

- Switching feeds, credentials, routes, or searches while work is in flight no
  longer lets stale loads, live reconnects, service creation, or mutations
  overwrite the current view.
- Notification follow, like, and repost actions are canceled when their row or
  account lifecycle ends, preventing late success, rollback, or error updates.
- Profile sections, conversations, and notifications now preserve loaded data
  and show contextual retry errors when only part of a refresh fails.
- Feed panels now release polling, streaming, transfer, and service-build work
  when their views close instead of retaining stale providers or models.
- Mastodon quote cards now use the quoted post's media previews.

## [0.4.18] - 2026-08-02

### Changed

- The main window now opens into a roomier balanced workspace, with a wider
  composer and equal Mastodon and Bluesky feed columns.
- Feed headers are now compact single rows: switch feeds from the title menu,
  open notifications from the persistent bell and unread badge, and find
  secondary feed actions in the overflow menu.
- The composer stays top-anchored with a compact trailing Post button, while
  denser timeline typography, spacing, avatars, and media show more posts
  without changing expanded post views.

## [0.4.17] - 2026-07-18

### Fixed

- Mastodon character counting now matches the server: links count as 23
  characters and remote mentions count only their local part, so posts with
  long URLs are no longer rejected locally (or stranded mid-thread) when the
  server would accept them.
- Photos with EXIF rotation (e.g. portrait iPhone shots) upload upright
  instead of sideways, and transparent images get a white background instead
  of black.
- Deleting a post can no longer race a background refresh and reappear in the
  feed for a moment before vanishing again.
- The unread notifications badge no longer clears itself (or sticks) when you
  switch tabs while notifications are still loading.
- Posts containing literal HTML entity text such as `&#39;` now render it
  as written instead of decoding it twice.
- Quoting on a Mastodon server older than 4.4 now reports that quotes aren't
  supported instead of silently publishing a plain post without the quote.
- Editing a Mastodon post no longer reverts its sensitive-media flag if it
  changed elsewhere since the feed loaded.
- Rapidly toggling like or repost on Bluesky can no longer leave an orphaned
  like/repost record stuck on the server.
- The Messages tab shows the real error when conversations fail to load,
  instead of always suggesting an app-password problem.
- Relative timestamps in feeds now tick as time passes instead of freezing at
  the moment the row rendered.
- A search retyped with identical text can no longer show results from the
  earlier, superseded request.
- Keychain write failures when saving credentials are now surfaced instead of
  silently ignored.

### Changed

- Feed, avatar, and preview images are cached in memory, so scrolling back
  through a feed no longer re-downloads and re-decodes them; image placeholders
  reserve the final image's aspect ratio, eliminating layout jumps.
- Videos no longer start buffering while off screen; they load when they
  become visible.
- Release builds staple notarization tickets strictly, sign nested code
  explicitly, and CI runs a single shared test workflow.

## [0.4.16] - 2026-07-09

### Fixed

- The reply composer now uses the same padding and fixed width as the other
  compose sheets, instead of rendering edge-to-edge and over-wide.

## [0.4.15] - 2026-07-06

### Fixed

- The unread notification badge clears when you open the Notifications tab and
  stays cleared, instead of reappearing the moment you switch away. Opening the
  tab now marks notifications seen as of that moment, matching the Bluesky app.
- The unread count sits on the Notifications tab itself rather than floating
  beside the tab strip, where it looked like it belonged to Messages.

## [0.4.14] - 2026-07-01

### Fixed

- A post with two or more images no longer renders wider than its feed column
  (which clipped the author name, avatar, and text off the left edge).

## [0.4.13] - 2026-06-30

### Added

- Drag image files or drag/paste image data straight into a compose post, and
  drag a post's image out to Finder or another app.
- Keyboard shortcuts to refresh both feeds (Cmd-R) and switch both feeds to
  Home, Notifications, or Messages (Cmd-1/2/3), also in a new View menu.

### Changed

- Like, repost, and reply counts roll when they change, the like/repost glyph
  gives a small bounce, and engagement actions add a trackpad haptic tick.
- Timeline photos lay out as a mosaic grid (one large image, or a two-to-four
  tile grid with a "+N" overflow) instead of a row of fixed thumbnails.
- Feeds show shimmering placeholder rows while the first page loads, and an
  empty feed shows a clear "No posts yet" state.
- Transient errors appear as a floating toast that doesn't shift the layout.
- Wider minimum window size so both feed columns stay legible; unified toolbar
  for a more integrated top bar; deeper card shadows in dark mode.
- Motion-driven effects (toast, scroll-to-top, shimmer) respect the system
  Reduce Motion setting.

## [0.4.12] - 2026-06-30

### Fixed

- Pressing Post or Send twice quickly (or with Cmd-Return) no longer publishes
  the same post or reply more than once.
- After a cross-post that failed partway through a thread, retrying now sends
  only the posts that didn't go through, instead of re-sending ones that already
  landed. Editing an already-published post is refused rather than duplicating it.
- An edited Mastodon post now shows its new text immediately everywhere it
  appears, instead of continuing to show the old text until relaunch.
- Verifying account credentials in Settings now saves exactly the values that
  were checked, even if you keep typing in the fields while it verifies.
- Search no longer briefly shows an error or spinner left over from a previous
  query after you've typed a new one.
- Opening a thread shows the focused post's latest like and repost counts when
  they changed while the thread was loading.
- The pointing-hand cursor no longer occasionally stays stuck after navigating
  away from a profile or image while hovering it.

### Changed

- Followers, following, who-liked, and who-reposted lists (both networks) and
  Bluesky direct-message conversations now load several pages deep instead of
  stopping at the first page.

## [0.4.11] - 2026-06-30

### Fixed

- Notification mentions and replies now render in full-strength text with
  tappable @mentions and links, instead of greyed-out, non-interactive text.

### Changed

- Updated TootSDK to 23.0.0.

## [0.4.10] - 2026-06-16

### Fixed

- Posting several images to Mastodon at once is more reliable — images are now
  processed one at a time before uploading, avoiding an intermittent failure.
- A profile whose pinned posts fail to load now still shows the timeline instead
  of an error.

### Changed

- Tab in the compose box moves to the next control instead of inserting a tab
  character.

### Removed

- The "new posts" indicator pill, which could show a count that didn't match the
  already-updated feed.

## [0.4.9] - 2026-06-16

### Added

- Search people and posts on both networks from a search field in each feed
  header; tap a result to open the profile or thread.
- Choose Mastodon post visibility (public, unlisted, followers-only, or
  mentioned-only) when composing or replying. Replies start at the parent post's
  visibility so a reply never widens its audience.
- Report posts and accounts on both networks, with a reason and optional note.
- Bookmarks and likes feeds, opened from a saved-posts menu in each feed header.
- Quote a post (a Bluesky quote, or a Mastodon quote where the instance supports
  it).
- Edit your own Mastodon posts (text and content warning); media is preserved.
- Pinned posts now show at the top of Mastodon profiles.
- Tap an avatar, banner, or post image to pop it out full-screen; click anywhere
  or press Esc to dismiss.
- A "Copy Link" action on the post menu.
- An "X new posts" pill that appears when new posts arrive while you're scrolled
  down; tap it to jump to the top.

### Fixed

- Profile, thread, and saved-post views now show an error with a Try Again
  button instead of a blank pane when a fetch fails.
- A failed like or repost reliably reverts instead of sticking.
- The unread badge no longer clears if marking notifications read fails on the
  server.
- A pinned post no longer appears twice on a profile.
- The edit and quote character counters use your instance's real limit, and you
  can't save an over-limit edit.
- An unreadable image is caught before posting, so it can't fail partway through
  a thread and strand earlier posts.
- Posts from some servers no longer lose their line breaks.

### Changed

- The compose, reply, edit, quote, and report sheets take Cmd-Return to submit
  and Esc to cancel.
- Empty and error states, list-row hover, and the editor sheets share a more
  consistent look.

## [0.4.8] - 2026-06-14

### Added

- Post text in the timeline is now selectable, so you can copy from a post
  without opening it first.

### Fixed

- The unread notification badge now updates when you return to the app and when
  you refresh manually, not only on the timed background poll. A notification
  that arrived while the app was in the background — common on Bluesky, which
  has no live stream — no longer stays hidden until the next poll or relaunch.

### Changed

- The feed and notification badge refresh every 30 seconds (was 60).

## [0.4.7] - 2026-06-13

### Added

- Notification rows show whether you already follow someone, so the Follow
  button reflects real state instead of always reading "Follow."
- Non-public Mastodon posts (unlisted, followers-only, direct) show a small
  indicator next to the timestamp.

### Fixed

- Bluesky errors now show a readable message instead of "ATAPIError error 0,"
  and a failed refresh no longer leaves a red banner stuck over the feed.
- Bookmark, pin, and like/repost counts now update immediately in thread and
  profile views instead of waiting for the next reload.
- Failed direct messages and failed follow/mute/block actions now show an
  error instead of silently doing nothing.
- Overlong image alt text is caught before posting instead of failing
  mid-upload and splitting a thread across networks.

### Changed

- Bluesky image uploads may now be up to 2 MB (raised from 1 MB), matching
  Bluesky's current limit, so images are compressed less aggressively.

## [0.4.6] - 2026-06-12

### Fixed

- Opening a reply now places the cursor after the prefilled @mentions
  instead of before them.

## [0.4.5] - 2026-06-10

### Fixed

- Posts heavy in emoji or other multi-byte text that fit Bluesky's
  300-character limit but exceed its 3,000-byte limit are now caught before
  posting, instead of publishing to Mastodon and then failing on Bluesky.
- Switching accounts no longer risks feeds quietly continuing to use a
  connection for the previous account when the change happens mid-load.

### Changed

- Posts publish to Mastodon and Bluesky at the same time instead of one
  after the other, and images upload concurrently, so cross-posts with media
  complete in roughly half the time.
- Feeds, notifications, profiles, and direct messages make fewer sequential
  network requests, and post rendering caches work it used to repeat.

### Security

- Mastodon instance URLs must use HTTPS so the access token can't be sent in
  cleartext; plain HTTP remains allowed only for localhost dev instances.

## [0.4.4] - 2026-06-08

### Added

- Reply, repost, like, and follow actions directly on notification rows.
- A direct-message conversation header that opens the other person's profile,
  and a timestamp under each message.

### Fixed

- Bluesky reposts no longer vanish from feeds and now show a "reposted by"
  attribution.
- Posts quoting an account you've blocked or muted are no longer shown.
- An over-limit or failed reply no longer reports "Reply sent" and loses the
  draft.
- The follow button on notifications can no longer accidentally unfollow
  someone you already follow.
- Like and repost counts update immediately in the timeline, matching the
  notification rows.
- Editing a post's text no longer moves the cursor to the start, and the
  composer leaves in-progress input-method composition alone.
- Images that can't be read when attaching now surface an error instead of
  being silently dropped.

### Changed

- Feeds, profiles, and notifications fetch the same content more completely,
  and the Bluesky handle is normalized so your own posts are recognized
  regardless of how you typed it at sign-in.

## [0.4.3] - 2026-06-08

### Added

- The app's dock icon shows a badge with the total number of unread
  notifications across both networks.

## [0.4.2] - 2026-06-07

### Added

- The App Sandbox is now enabled, containing the app with only the
  network-client and user-selected-file entitlements it needs.

### Changed

- Release builds stamp their version from the git tag, so a build reports the
  version it actually shipped as.
- Links in posts, profile bios, and richtext only open `http`/`https` URLs;
  other schemes (`file://`, custom app schemes) are no longer tappable.
- Feeds, profiles, and the notification list fetch several pages deep at each
  platform's maximum page size, instead of a single short page.
- Credentials are stored in the Keychain as this-device-only.

### Fixed

- Like, repost, and delete failures in thread and profile views now surface an
  error and roll back, instead of failing silently.
- A target that already received the current post is locked until the post is
  edited, so a partly-failed cross-post can't be duplicated by posting again.
- Switching feed columns no longer briefly shows the previous column's
  notifications or messages.
- Animated GIFs are bounded in memory and oversized downloads are skipped.

## [0.4.1] - 2026-06-07

### Fixed

- Compose footer layout: the Post button is now a full-width button with the
  Mastodon and Bluesky target pills centered above it, instead of being
  squeezed to a sliver in the narrow compose column.

## [0.4.0] - 2026-06-07

### Added

- Social graph: follow and unfollow, mute and block, and followers/following
  lists for any profile.
- Notifications tab with an unread badge, covering mentions, replies, likes,
  reposts, follows, and quotes.
- Follow back from a notification, and open a profile by tapping its avatar in
  the notifications list.
- Post management and engagement: delete your own posts, bookmark, pin and
  unpin (Mastodon), and view who liked or reposted a post.
- Bluesky direct messages, including a conversation list and inline composer.
- Live Mastodon streaming so feeds refresh as new posts arrive.
- Inline playback of animated GIFs and video in feeds.

### Changed

- Refreshed visual design across feeds and compose.
- Profile bio links now route through the in-app profile handler instead of the
  browser.
- Only genuine links are colored in post and bio text; plain `@text` is no
  longer styled as a link.

### Fixed

- Bluesky follow now works (it was sending a handle where a DID was required).
- Navigating from one profile straight to another now reloads the view.
- Off-screen GIF and video playback is paused so it no longer decodes in the
  background.
- Notifications are marked read only up to the newest item you have seen, so a
  notification that arrives after the list loads is not silently marked read.
- DM conversation list refreshes after sending, and a conversation's unread dot
  clears when it is opened.

## [0.3.5] - 2026-06-05

### Added

- Bluesky richtext facets resolve into clickable links.

## [0.3.4] - 2026-06-05

### Changed

- Profile links open in-app instead of launching the browser.

## [0.3.3] - 2026-06-05

### Fixed

- Test runs use an isolated UserDefaults suite, so running the test suite no
  longer wipes real app settings.

## [0.3.2] - 2026-06-05

### Added

- App-layer tests (the test target is now `CrossPostTests`).

### Changed

- Bluesky replies no longer prefill an `@mention`, and refreshing a feed snaps
  it back to the top.

### Fixed

- Unit tests no longer prompt for the Keychain password.

## [0.3.1] - 2026-06-05

### Fixed

- Mastodon mentions and links render as clickable links rather than
  `label (url)` text.

## [0.3.0] - 2026-06-05

### Added

- Redesigned feed and compose UI with per-platform accent colors and native
  window chrome.
- In-app profiles and thread navigation, with a pop-out post detail view.
- Link and quote cards, including pulled quote images.
- Bluesky mentions are hydrated to show their images, cards, and quotes.
- Engagement counts and styled, clickable links on posts.
- App version shown in Settings.

### Changed

- The two feed columns are now equal width.

### Fixed

- Duplicate boost IDs, partial cross-post failures, and image MIME handling.

## [0.2.1] - 2026-06-02

### Added

- Reply-context view showing the post you are replying to.
- Replies prefill the author's `@mention` (and other participants, excluding
  yourself) so they post as real replies.

### Fixed

- Duplicate cross-posts when retrying after a partial failure.
- Optimistic action reverts, refresh/column-switch state, and preservation of
  unknown post visibility.

## [0.2.0] - 2026-06-02

### Changed

- Renamed the app to CrossPost and added an MIT license.
- Updated CI actions to the Node 24 runtime.

## [0.1.0] - 2026-06-02

Initial release.

### Added

- Three-column layout: compose on the left, with Mastodon and Bluesky feeds
  side by side.
- Cross-post to Mastodon and Bluesky at once, with per-target length validation
  and image attachments fitted under each platform's byte budget.
- Inline thread composer for posting a chain of posts.
- Read feeds with boost/repost attribution, reply inline, and optimistic
  like/repost actions.
- Mastodon (TootSDK) and Bluesky (ATProtoKit) service adapters.
- Keychain-backed credential storage.
- Signed and notarized Developer ID release builds produced by CI.

[0.6.3]: https://github.com/jamtur01/CrossPost/releases/tag/v0.6.3
[0.6.2]: https://github.com/jamtur01/CrossPost/releases/tag/v0.6.2
[0.6.1]: https://github.com/jamtur01/CrossPost/releases/tag/v0.6.1
[0.6.0]: https://github.com/jamtur01/CrossPost/releases/tag/v0.6.0
[0.5.1]: https://github.com/jamtur01/CrossPost/releases/tag/v0.5.1
[0.5.0]: https://github.com/jamtur01/CrossPost/releases/tag/v0.5.0
[0.4.22]: https://github.com/jamtur01/CrossPost/releases/tag/v0.4.22
[0.4.21]: https://github.com/jamtur01/CrossPost/releases/tag/v0.4.21
[0.4.20]: https://github.com/jamtur01/CrossPost/releases/tag/v0.4.20
[0.4.19]: https://github.com/jamtur01/CrossPost/releases/tag/v0.4.19
[0.4.18]: https://github.com/jamtur01/CrossPost/releases/tag/v0.4.18
[0.4.17]: https://github.com/jamtur01/CrossPost/releases/tag/v0.4.17
[0.4.16]: https://github.com/jamtur01/CrossPost/releases/tag/v0.4.16
[0.4.15]: https://github.com/jamtur01/CrossPost/releases/tag/v0.4.15
[0.4.8]: https://github.com/jamtur01/CrossPost/releases/tag/v0.4.8
[0.4.7]: https://github.com/jamtur01/CrossPost/releases/tag/v0.4.7
[0.4.6]: https://github.com/jamtur01/CrossPost/releases/tag/v0.4.6
[0.4.5]: https://github.com/jamtur01/CrossPost/releases/tag/v0.4.5
[0.4.4]: https://github.com/jamtur01/CrossPost/releases/tag/v0.4.4
[0.4.3]: https://github.com/jamtur01/CrossPost/releases/tag/v0.4.3
[0.4.2]: https://github.com/jamtur01/CrossPost/releases/tag/v0.4.2
[0.4.1]: https://github.com/jamtur01/CrossPost/releases/tag/v0.4.1
[0.4.0]: https://github.com/jamtur01/CrossPost/releases/tag/v0.4.0
[0.3.5]: https://github.com/jamtur01/CrossPost/releases/tag/v0.3.5
[0.3.4]: https://github.com/jamtur01/CrossPost/releases/tag/v0.3.4
[0.3.3]: https://github.com/jamtur01/CrossPost/releases/tag/v0.3.3
[0.3.2]: https://github.com/jamtur01/CrossPost/releases/tag/v0.3.2
[0.3.1]: https://github.com/jamtur01/CrossPost/releases/tag/v0.3.1
[0.3.0]: https://github.com/jamtur01/CrossPost/releases/tag/v0.3.0
[0.2.1]: https://github.com/jamtur01/CrossPost/releases/tag/v0.2.1
[0.2.0]: https://github.com/jamtur01/CrossPost/releases/tag/v0.2.0
[0.1.0]: https://github.com/jamtur01/CrossPost/releases/tag/v0.1.0
