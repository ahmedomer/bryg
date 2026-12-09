# Privacy guide: what to show and where

Apple requires a privacy policy in **two places**: a URL in App Store Connect, and a link inside the app. You also fill in the App Privacy questionnaire, which produces the "privacy label" shown on the store page. Everything here is already written. These steps publish it and fill in the forms.

## 1. Publish the privacy policy and support pages

The pages are in `docs/` and are served by GitHub Pages:

| File | Public URL |
|---|---|
| `docs/privacy.md` | https://ahmedomer.github.io/bryg/privacy.html |
| `docs/support.md` | https://ahmedomer.github.io/bryg/support.html |
| `docs/index.md` | https://ahmedomer.github.io/bryg/ |

**To publish:**

1. Merge this branch into `master` and push.
2. On GitHub, open the **bryg** repository, then **Settings → Pages**.
3. Under **Build and deployment**, set **Source** to *Deploy from a branch*, **Branch** to `master` and **Folder** to `/docs`, then save.
4. After a minute or two, open the URLs above to confirm they load.

> GitHub Pages needs a **public** repository on the free plan. If you would rather host elsewhere, for example your own website, publish the same text there and change the two URLs in `BRYG/App/AppLinks.swift` and in [metadata.md](metadata.md).

**Contact details:** the pages point to GitHub Issues for contact. If you would like people to email you, add an address to the *Contact* sections of `docs/privacy.md` and `docs/support.md`. Your support URL must offer a way to reach you.

## 2. Link it inside the app

Already done. The **About (i)** button on the home screen opens a screen with **Privacy Policy** and **Support** links, plus the version number. The URLs live in `BRYG/App/AppLinks.swift`.

## 3. Fill in App Store Connect

### Privacy Policy URL
**App Store Connect → BRYG → App Privacy → Privacy Policy URL:**
`https://ahmedomer.github.io/bryg/privacy.html`

### App Privacy questionnaire ("privacy label")
**App Store Connect → BRYG → App Privacy → Get Started / Edit:**

- **Do you or your third-party partners collect data from this app?** → **No, we do not collect data from this app.**

The store page will then show **Data Not Collected**.

This answer is accurate because:

- the app makes no network requests and contains no third-party SDKs
- progress is stored only on the device (`UserDefaults`)
- crash reports from Apple's opt-in device analytics do **not** count as data you collect, according to Apple's own guidance

> If you ever add analytics, crash reporting, ads, accounts or iCloud sync, update the privacy policy, the questionnaire and `BRYG/Resources/PrivacyInfo.xcprivacy` **before** releasing that version.

### Privacy manifest
Already in the app: `BRYG/Resources/PrivacyInfo.xcprivacy` declares no tracking and no collected data. It also declares the one "required reason" API the app uses, `UserDefaults`, with reason `CA92.1` (the app reads and writes its own settings). Nothing to do here. Xcode bundles it automatically.

### Export compliance
Already handled. The app declares `ITSAppUsesNonExemptEncryption = NO`, so App Store Connect won't ask about encryption when you upload.

## 4. Check before submitting

- [ ] `privacy.html` and `support.html` load in a browser
- [ ] In the app, About → Privacy Policy opens the page
- [ ] Privacy Policy URL is set in App Store Connect
- [ ] App Privacy is set to **Data Not Collected**
- [ ] Support URL is set on version 2.0
- [ ] The description and screenshots mention no leaderboards or Game Center ([metadata.md](metadata.md))
