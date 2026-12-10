# App Store metadata: BRYG 2.0

Copy each field into **App Store Connect → BRYG → iOS App → 2.0**. Character counts were checked against Apple's limits.

| | |
|---|---|
| Version | 2.0 (build 1) |
| Bundle ID | `com.ahmedomer.bryg` |
| SKU / Apple ID | existing app, id 1007459535 |
| Price | Free |
| Minimum OS | iOS 26 |

## App information

These fields apply to every version: **App Store Connect → App Information**.

### Name (26/30)
```text
BRYG: Color Sorting Puzzle
```

### Subtitle (30/30)
```text
Slide blocks. Sort the colors.
```

### Category

- **Primary:** Games
- **Game subcategories:** Puzzle, Board
- **Secondary:** none

### Content rights
Does the app contain, show or access third-party content? **No.**

### Age rating
Answer **None** or **No** to every question in the questionnaire. There's no violence, mature themes, gambling, user-generated content, messaging, web access, advertising or purchases. The result should be **4+**.

## Version 2.0

### Promotional text (143/170)
Can be changed at any time without a new review.
```text
Four colors. One empty space. Slide every block into its corner in as few moves as you can. Five boards, from a quick 4×4 to the classic 16×16.
```

### Description (1218/4000)
```text
BRYG is a calm, minimal sliding puzzle about putting colors in their place.

The board is filled with blue, red, yellow and green blocks and a single empty space. Slide the blocks until blue fills the top-left corner, red the top-right, yellow the bottom-left and green the bottom-right. Do it in as few moves as you can.

HOW TO PLAY
• Swipe to slide a block into the empty space.
• Tap a block in line with the empty space to slide the whole row or column.
• Every block that moves counts as one move. Fewest moves wins.

FIVE BOARDS TO MASTER
Start with a quick 4×4 warm-up, then unlock 6×6, 8×8 and 12×12 on the way to the classic 16×16, with 255 blocks to sort. Every board is freshly shuffled and always solvable.

PLAY AT YOUR PACE
• No timers, no lives, no pressure
• Your game is saved after every move
• Your best score is kept for every board size
• Works completely offline

NOTHING IN THE WAY
• No ads
• No in-app purchases
• No accounts
• No data collected

DESIGNED FOR EVERYONE
• iPhone and iPad
• Light and dark mode
• VoiceOver actions for every move
• Shapes on blocks when Differentiate Without Color is on
• Respects Reduce Motion

BRYG is named after its four colors: Blue, Red, Yellow and Green.
```

### Keywords (95/100)
Separate with commas and no spaces. Words already in the name or subtitle (bryg, color, sorting, puzzle, slide, sort) count automatically, so they're left out to make room for others.
```text
sliding,blocks,tiles,logic,brain,minimal,strategy,board,offline,relaxing,15,zen,quadrant,colour
```

### What's New in This Version (438/4000)
```text
BRYG has been rebuilt from the ground up.

• A new minimal design, with light and dark mode
• Five board sizes, from 4×4 to the classic 16×16. Solve one to unlock the next.
• Tap a block to slide a whole row or column
• Your game is saved after every move
• Best scores for every board size
• Full iPad support and accessibility improvements

Leaderboards have been retired. BRYG is now ad-free, account-free and works completely offline.
```

### URLs

| Field | Value |
|---|---|
| Support URL (required) | `https://ahmedomer.github.io/bryg/support.html` |
| Marketing URL (optional) | `https://ahmedomer.github.io/bryg/` |
| Privacy Policy URL (required) | `https://ahmedomer.github.io/bryg/privacy.html` |

These pages are in `docs/`. See [privacy-guide.md](privacy-guide.md) for how to publish them.

### Copyright
```text
2026 Ahmed Omer
```

### Game Center
Turn **off** the Game Center option on this version. The app no longer uses Game Center, and any old leaderboards stay in App Store Connect but are not shown.

## Screenshots

Apple needs at least one set for each device family the app supports. Smaller sizes are scaled down from these automatically.

| Device | Simulator | Size (portrait) | Required |
|---|---|---|---|
| iPhone 6.9" | iPhone 18 Pro Max | 1320 × 2868 | Yes |
| iPad 13" | iPad Pro 13-inch | 2064 × 2752 | Yes, because the app supports iPad |

Generate both sets with:

```sh
scripts/app-store-screenshots.sh
```

It captures the real app on both simulators (9:41 status bar, light and dark mode), then lays out each screenshot: a headline on one of the four block colors, with the screen in a device frame. The finished PNGs land in `appstore/screenshots/` (git-ignored), named `iphone-*` and `ipad-*`. Upload them in this order:

| # | Screen | Background | Headline | Subheadline |
|---|---|---|---|---|
| 1 | 8×8 board partway through | Blue | Sort the colors. | Slide every block into its corner. |
| 2 | Home, three sizes solved and 12×12 in progress | Red | Start small. Go big. | From a quick 4×4 to the classic 16×16. |
| 3 | 6×6 board with a few blocks left | Yellow | Every move counts. | Slide one block, or push a whole line. |
| 4 | Win sheet with "New best!" | Green | Beat your best. | Your best score is kept for every board. |
| 5 | 16×16 board in dark mode | Near-black | Just you and 255 blocks. | Calm, private and fully offline. |

To change the words or colors, edit `scripts/app-store-screenshots.swift`; to change a screen, edit `BRYGUITests/AppStoreScreenshots.swift`.

## App Review information

- **Sign-in required:** No
- **Contact:** your name, phone and email. These are only visible to Apple.
- **Notes:**

```text
BRYG is a single-player puzzle game. No sign-in, network access or special setup is needed.

How to play: swipe to slide a block into the empty space, or tap a block in the same row or column as the empty space to slide that line. Gather each color into its corner: blue top-left, red top-right, yellow bottom-left, green bottom-right.

Only the 4×4 board is available at first. Solving it unlocks 6×6, and so on up to 16×16.

The app collects no data and contains no ads, purchases or third-party SDKs. The privacy policy is linked from the About (i) button on the home screen.
```

## Accessibility Nutrition Labels (optional)

Only declare features you have checked on a device, playing the app's common tasks from start to finish:

| Feature | Supported? |
|---|---|
| Dark Interface | Yes |
| Differentiate Without Color Alone | Yes (shapes on blocks) |
| Reduced Motion | Yes |
| Sufficient Contrast | Check before declaring |
| VoiceOver | Moves are available as VoiceOver actions. Declare only after playing a full game with VoiceOver on. |
| Larger Text | Check before declaring |
| Voice Control, Captions, Audio Descriptions | Not applicable or not verified |
