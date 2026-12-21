# Hybrid Edition

**An offline-first journal for Android.** Write about your day, track your mood, and revisit memories through photos, songs, places, and people. No account required.

This is an **independent, modified version of [Daily You](https://github.com/Demizo/Daily_You) by Demizo**, maintained by [TraxDinosaur](https://github.com/TraxDinosaur). It adapts selected features from [June](https://github.com/DenserMeerkat/June) by DenserMeerkat. It is not the official app of either project.

[Download the latest release](https://github.com/TraxDinosaur/DailyYou/releases/latest) · [Changelog](CHANGELOG.md) · [Privacy](PRIVACY.md) · [Report an issue](https://github.com/TraxDinosaur/DailyYou/issues)

<p align="center">
  <img width="22%" src="fastlane/metadata/android/en-US/images/phoneScreenshots/1_home.png" alt="Journal home">
  <img width="22%" src="fastlane/metadata/android/en-US/images/phoneScreenshots/2_gallery.png" alt="Entry gallery">
  <img width="22%" src="fastlane/metadata/android/en-US/images/phoneScreenshots/3_stats.png" alt="Mood statistics">
  <img width="22%" src="fastlane/metadata/android/en-US/images/phoneScreenshots/4_entry_view.png" alt="Journal entry">
</p>

## What's new in 1.2.1

- **Record a mood** from the Android home screen widget or a daily reminder.
- **Find an entry** with indexed fuzzy search. Filter by the last 7 or 30 days, this month, this year, or last year.
- **Explore a year** by tapping a month heading in the calendar. The grid highlights days with entries and supports Gregorian and Jalali dates.
- **Browse by tag** by tapping its log count in tag settings. Choose a pill, rounded, or square shape alongside an icon and color.
- **Read side by side** on wide screens with the entry list beside the selected journal entry.
- **Recover deleted entries** with optional retention. Automatic backups also verify the uploaded file size before rotating older archives.

See the [upstream synchronization report](UPSTREAM_SYNC.md) for details on Daily You 3.12.0 and the features adapted from June 2.4.0.

## Install or upgrade

Requires **Android 7.0 or later**. Android package: `com.traxdinosaur.dailyyou`.

> [!IMPORTANT]
> Before upgrading, create a full journal backup under **Settings → Backup & Restore** and keep a separate copy. Version 1.2.1 upgrades the database to schema 11. Older versions cannot open the upgraded database.

1. Open [Releases](https://github.com/TraxDinosaur/DailyYou/releases) and select the version you want.
2. Download the universal APK. For 1.2.1, choose `Daily-You-Hybrid-v1.2.1.apk`. The matching `.apk.sha256` file contains its checksum.
3. Open the APK and tap **Install** or **Update**. If prompted, allow installation from the app you used to open the APK.
4. Open the journal and check your entries and attachments. Keep the pre-upgrade backup.

**If Android rejects the update, do not uninstall the existing app.** Check the package and signing certificate first. Uninstalling can erase local journal data.

### Import from another journal

Open **Settings → Backup & Restore → Import From Another App**. Supported sources include Day One, StoryPad, Daylio, Daybook, Diarium, Diaro, My Brain, OneShot, Pixels, Markdown, and Daily You JSON. Day One ZIP imports can contain multiple journals.

To recover a full backup from this app, use **Restore** instead. A settings export contains preferences, not journal entries.

## Everyday journaling

| Feature             | What you can do                                                                      |
| ------------------- | ------------------------------------------------------------------------------------ |
| Editor              | Write in Markdown, reuse templates, and attach photos, video, or audio.              |
| Music and places    | Save music links, cache covers, and add locations with GPS or manual coordinates.    |
| People and Spaces   | Mention people with `@name` and organize entries into spaces such as work or travel. |
| Mood and statistics | Customize mood icons and colors, track habits, and review streaks.                   |
| Security            | Use a PIN, biometric unlock, screen protection, and password-protected backups.      |

## Storage, recovery, and privacy

**Recently deleted is off by default.** Under **Settings → Backup & Restore**, choose **7, 30, or 90 days** to retain newly deleted entries and attachments. Changing the setting does not change existing expiry dates. Restore items from **Recently deleted** before they expire. Expired items are removed on normal startup. Full backups include retained items, and WebDAV deletion waits for permanent removal and a subsequent sync.

**Network access is optional.** Writing, browsing, and searching work offline. Online maps, music lookups, WebDAV, and release checks require network access. Startup update checks are off by default. With network access enabled, opt in under **Settings → About** to check GitHub at most once a day. The app does not automatically install updates.

Read the [privacy policy](PRIVACY.md) for details about external services and backups.

## License and attribution

This project is licensed under [GNU GPL version 3](LICENSE.txt). See [Additional Terms](ADDITIONAL_TERMS.md) for the naming, attribution, and distribution requirements that apply to Demizo's work.

Thanks to [Demizo and the Daily You contributors](https://github.com/Demizo/Daily_You) for the Flutter journal, storage, and backup foundations, and to [DenserMeerkat and the June contributors](https://github.com/DenserMeerkat/June) for the journaling workflows that inspired these adaptations.
