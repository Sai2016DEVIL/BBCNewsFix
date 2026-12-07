# BBC News Fix — v1.4.0

Unofficial legacy-iOS reader and original-app diagnostics project by Sai_2016DEVIL.

## Included
- Native Objective-C reader targeting iOS 6.0+ / ARMv7.
- Six RSS sections, search, refresh, local cache, bookmarks, article view and RSS thumbnails.
- BBC News branding assets integrated into the standalone reader. The project is independent and is not endorsed by or affiliated with the BBC.
- Diagnostic tweak scoped only to the original `uk.co.bbc.news` app. It records request URL paths, query parameter NAMES, methods, response status, content type, byte counts, redirects and transport errors. It never records query values, cookies, headers generally, credentials or response bodies.
- Cydia metadata, repository generator, CI workflow and static validation scripts.

## Original BBC News 3.9.1 repair status
**The original app is not yet repaired.** The diagnostic package now captures more request paths, query-key names and synchronous-request results. The known BBC internal API documents `/fd/abl` and `/fd/app-article-api`, but that documentation does not prove the old 3.9.1 binary uses the same request contract or response schema. An adapter written without the phone's actual failing requests could break the app further. The next required input is the generated `BBCNewsFix.log` from a run of the original app. See `docs/ORIGINAL_APP_API.md`.

## Build
See `docs/BUILDING.md`. This is source only; no `.deb` is included. Compile with Theos/Xcode and test on an actual ARMv7 device.
