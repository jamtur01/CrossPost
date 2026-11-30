# CrossPost

A native macOS app for reading and posting to **Mastodon** and **Bluesky** side by
side. It opens into three columns — a composer plus a live feed for each network —
so you can write once and publish to both, and reply to, like, or repost individual
posts without leaving the window.

<img width="2928" height="1758" alt="Screenshoot 2026-08-03 at 09 42 37@2x" src="https://github.com/user-attachments/assets/02623f42-899d-496f-bae4-26fb9cdd1b83" />

## Features

- **Three-column window** — Compose · Mastodon · Bluesky, with a draggable composer divider.
  Hide or show the composer with ⇧⌘C without losing the draft.
- **Cross-post** a single post or a whole thread to both networks at once, with
  images (and alt text). Posts are validated first: if anything is empty or over a
  network's limit (Bluesky 300, Mastodon from your instance), nothing is sent and
  the offending post/network is named.
- **Feeds** per network with **Home**, **Notifications**, and **Messages**.
  Mastodon updates live over its streaming socket; Bluesky, and Mastodon while its
  stream is down, refresh every 30 seconds while the app is active, and both refresh
  on demand. The bell in each column header shows unread notifications. Posts that
  arrive while you're scrolled down Home don't move what you're reading; a
  "3 new posts" pill under the column header takes you back to the top.
- **Per-post actions** — reply (scoped to that one network), like/favourite,
  repost/boost, and bookmark from the action bar; the **…** menu holds delete and
  pin for your own posts, who liked or reposted, and open the original in your
  browser. Each column's **…** menu opens your Bookmarks and Likes on that network;
  older ones load as you scroll to the end of the list.
- **Rich rendering** — inline images, animated GIFs and video, link preview cards,
  quoted posts, and clickable links and mentions. Boosts/reposts show a "boosted by"
  attribution.
- **Content warnings and sensitive media** — a post with a content warning shows
  only the warning until you click **Show post**, and sensitive images, videos, and
  link preview images stay blurred or covered until clicked. On Bluesky, moderation
  and media labels are covered the same way, using Bluesky's default label settings.
  What you reveal stays revealed until you quit.
- **In-app profiles & threads** — tap an avatar, mention, or profile link to open a
  profile or expand a thread in place, with followers/following lists.
- **Social graph** — follow/unfollow, mute, and block other accounts from a profile.
  Your own profile hides these controls.
- **Mention autocomplete** — type `@` to search both networks; each network gets the
  mention in its own format, with a per-network preview before posting.
- **Direct messages** — read and send Bluesky and Mastodon DMs in the Messages tab, and
  start a new conversation from a profile or the Messages header. Mastodon DMs that
  @mention someone outside the conversation are refused, since Mastodon would deliver
  them to that person too.
- **Keyboard navigation** — move through Home, notifications, threads, profiles, saved
  posts, search results, and messages, open and act on posts, and switch between the
  feeds and the composer without the mouse. **Help › Keyboard Shortcuts** (⌘/) lists
  every key.
- **Reading controls** — Standard, Larger, and Largest text in Settings; persistent network
  names in navigation headers; Retry and Open original actions for failed images.
- **Recent posts** — while the composer is empty it lists your last 50 CrossPost
  sends from the signed-in accounts, with each network's reply, repost, and like
  counts, read from your own recent posts when the list appears, every minute while
  it is visible, on Refresh All, and twice in the two minutes after a send. Click a
  network's counts to open that copy's thread in its column. The history is plain
  JSON (`sent-history.json`) in the app's Application Support folder. If that file
  can't be read, **Start New History** keeps it under a new name and starts a fresh
  one.
- **Active draft recovery** — text, images, alt text, audiences, destinations, and partial
  thread progress are saved locally across quits.
- **Automatic updates** via [Sparkle](https://sparkle-project.org), from this repo's
  GitHub releases. **CrossPost → Check for Updates…** checks on demand.
- **Sandboxed**, Developer ID-signed and notarized. Credentials are stored in the
  **macOS Keychain** (this-device-only); instance URL and handle live in app
  preferences.

## Requirements

- macOS 15 (Sequoia) or later
- Xcode 27.1+ and [XcodeGen](https://github.com/yonaskolb/XcodeGen)
  (`brew install xcodegen`) to build from source

## Build & run

The Xcode project is generated from `project.yml`, so generate it first:

```bash
xcodegen generate
open CrossPost.xcodeproj   # then ⌘R
```

Or build a standalone app bundle into `build/CrossPost.app`:

```bash
./build.sh          # build only
./build.sh --run    # build, then launch
./build.sh --release
```

`CrossPost.xcodeproj` and `build/` are gitignored — regenerate after cloning.

## Configure accounts

Open **Settings** (⌘,):

- **Mastodon** — your instance URL (a bare host like `hachyderm.io` is fine; the
  scheme is added for you) and an access token. Create the token on your instance
  under **Preferences → Development → New application** with the **`read`** and
  **`write`** scopes, then copy "Your access token". Click **Verify & Save**.
- **Bluesky** — your handle (e.g. `you.bsky.social`) and an **app password**
  (bsky.app → **Settings → Privacy and security → App passwords**), *not* your main
  password. Enable Direct Messages access on the app password to use DMs.
  Click **Verify & Save**.

A network without saved credentials shows a "Connect in Settings" prompt instead of
a feed.

## Using it

- **Compose** (left column): type a post; **Add post to thread** stacks more posts
  inline; attach images with alt text. Each post's counter shows every selected
  network against its own limit (for example "0/500 Mastodon · 0/300 Bluesky").
  Under the last post, toggle **Mastodon** / **Bluesky** (both on by default), review
  each network's audience beside it, and press **Post** (⌘↩). Bluesky posts are
  public; the visibility menu applies only to Mastodon. The **Editing** menu under
  the composer title shows the text each network will receive. On success the
  submitted draft clears; edits made during posting remain. Per-network outcomes
  show inline. **Retry** sends only unsent posts. An already-published prefix cannot
  be edited and resent; add a post to continue that thread, or choose **New Draft…**
  from the composer's **…** menu. Interrupted sends require checking your profiles
  before starting a new draft.
- **Feeds** (middle/right): switch **Home** / **Notifications** / **Messages**,
  refresh, and on any post use **reply**, **like**, **repost**, **bookmark**, or the
  overflow menu (**delete**/**pin** your own, **open in browser**, who liked or
  reposted). Replies open a sheet scoped to that network only. Tap an avatar,
  mention, or profile link to open a profile or thread in place.

### Keyboard

Click a row, or press Esc in the composer, to give a list the keyboard. The
focused row carries the system focus ring; each column keeps its own while you work
in the other. **Help › Keyboard Shortcuts** (⌘/) shows every shortcut, and the
**Post** menu lists the feed keys.

| Key | Action |
| --- | --- |
| ↓ / J, ↑ / K | Next / previous item |
| Space / ⇧Space | Page down / up |
| Return | Open the thread, profile, or conversation |
| Esc | Back (in a list); return to the last list (in the composer) |
| R / L / B | Reply / like / boost or repost |
| ← / → | Mastodon column / Bluesky column |
| ⌘N | New post: shows the composer and puts the caret in it |

The keys work in Home, notifications, threads, profiles, saved posts, search results,
and messages. On a notification, Return opens its post, or the profile for a follow;
R/L/B do nothing on a notification without a post. In Search, Esc in the field moves to
the results. In a conversation, Return moves to the message field and Esc moves back.
Single keys never act while you type. No key deletes a post.

### Behavior notes

- Length is counted in grapheme clusters. Mastodon's URL/mention discounting isn't
  modeled, so the check is slightly stricter than Mastodon requires.
- Threads link automatically (each post replies to the previous).
- Networks are independent — if a post fails on one, the other still goes through.
- Images are re-encoded to JPEG under each network's per-image limit (max 4 per
  post): 1 MB on Bluesky, and on Mastodon the size your instance reports (10 MB if
  it reports none).
- Feeds, profiles, and notifications are fetched several pages deep at each
  platform's maximum page size.
- Only `http`/`https` links are tappable; other schemes from remote content are
  rendered as plain text.

## Architecture

- `Sources/Core` — UI-independent, unit-tested logic: models, `PostValidator`,
  `runThread` (thread linking), `CrossPostCoordinator`, `CredentialStore` (Keychain),
  `ImageProcessor`, and the `MastodonPoster`/`BlueskyPoster` adapters.
- `Sources/Core/Feed` — feed logic: the SDK-free `FeedPost`/`FeedNotification`/
  `Conversation` models, the `FeedService` adapters over both SDKs (feeds,
  notifications, DMs, social graph, post management), and the unit-tested
  `HTMLRenderer`, `RichTextLinks`, `WebLink`, `FeedMerge`, and `BlueskyThreadRef`
  helpers.
- `Sources/App` — SwiftUI: the three-column `MainView`, feed panels with in-place
  navigation (post cards, threads, profiles, notifications, messages, media players),
  the reply/quote/edit/report sheets, the compose column, settings, and the
  `AccountStore`/`PosterFactory`/`FeedServiceFactory` glue.

The app runs in the App Sandbox (`CrossPost.entitlements`). Built on
[TootSDK](https://github.com/TootSDK/TootSDK) (Mastodon) and
[ATProtoKit](https://github.com/MasterJ93/ATProtoKit) (Bluesky). The app icon is
generated by `scripts/make_app_icon.swift`.

## Tests and lint

```bash
xcodebuild test -project CrossPost.xcodeproj -scheme CrossPost -destination 'platform=macOS'
./lint.sh            # SwiftFormat check + swiftlint --strict
```

`git config core.hooksPath .githooks` runs `./lint.sh` before each commit.

## Continuous integration & releases

**CI** (`.github/workflows/ci.yml`, which calls `test.yml`) lints, builds, and runs
the tests on every push to `main` and on pull requests. PMD checks Swift duplication
before the macOS build, with a 35-token minimum for sources and scripts and 70 for tests.
CI rejects new clone groups or extra copies of existing groups using the checked-in
baseline in `scripts/swift-duplication-baseline.json`. After removing copies, run
the workflow's PMD scans locally. Pass both reports to
`python3 scripts/check-swift-duplication.py --print-baseline` and save the output
to the baseline file.

**Releases** (`.github/workflows/release.yml`) trigger on `v*` tags: they build an
Apple Silicon Release bundle, stamp its version from the tag, **code-sign it with a
Developer ID and notarize it with Apple**, then publish a GitHub Release whose notes
are taken from the matching `CHANGELOG.md` section, with a notarized DMG and a
zip of the app attached.

### Cutting a release

1. **Add a `CHANGELOG.md` entry** for the new version, e.g. `## [0.4.3] - 2026-06-08`,
   following [Keep a Changelog](https://keepachangelog.com/) (Added / Changed / Fixed),
   and add its link reference at the bottom of the file. This is **required**: the
   release workflow fails fast if the tag has no matching changelog section.
2. Commit and push to `main`.
3. Tag and push (the tag must be `v` + the changelog version):

   ```bash
   git tag v0.4.3
   git push origin v0.4.3
   ```

The workflow builds, signs, notarizes, and publishes the release with notes from the
changelog. The bundle's `MARKETING_VERSION` is set from the tag, so it reports the
version it shipped as — no manual `project.yml` bump needed for releases.

To rewrite **existing** releases' notes after editing `CHANGELOG.md`, run the
**Sync Release Notes** workflow (`.github/workflows/sync-release-notes.yml`) from the
Actions tab.

Signing/notarization requires these repository secrets: `MACOS_CERTIFICATE_P12`,
`MACOS_CERTIFICATE_PASSWORD`, `MACOS_CODESIGN_IDENTITY`, `APPLE_ID`,
`MACOS_API_ISSUER_ID` (your Developer Team ID), and `APPLE_APP_SPECIFIC_PASSWORD`.

## License

[MIT](LICENSE) © James Turnbull
