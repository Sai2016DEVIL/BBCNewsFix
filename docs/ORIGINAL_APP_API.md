# Original BBC News 3.9.1 API investigation

## What is known
Unofficial public documentation for a later generation of the BBC News internal API describes:
- `https://news-app.api.bbc.co.uk/fd/abl` — page/index data.
- `https://news-app.api.bbc.co.uk/fd/app-article-api` — full story contents.
- English client name `Chrysalis`; documented client versions include `pre-7`.

This documentation is an investigation lead, not proof that BBC News 3.9.1 uses these exact paths, parameters or JSON structures. The endpoint documentation also describes the older story response as deprecated. The app's 410 video failure may use a separate media/playback service and cannot be fixed by changing the article API alone.

## What v1.4.0 captures
- `NSURLConnection` request creation/start and synchronous request response.
- `NSURLSession` completion-handler and delegate-style task creation, plus task resume events.
- URL scheme/host/path with query values removed.
- Query parameter names only (for example `clientName,page`), never values.
- HTTP method, request body byte count (not contents), response status, content type, response byte count, redirect path and error domain/code.

It does not capture cookies, credentials, arbitrary headers, request bodies or response bodies. It is intentionally a diagnostic package, not an API patch.

## Capture steps
1. Back up the iPhone and install the diagnostic `.deb` built from this source.
2. Fully close BBC News 3.9.1, then launch it again.
3. Reproduce the failures separately: open headlines, open one article, then try one video.
4. In Filza, open the BBC News app container and locate `Library/Logs/BBCNewsFix.log`.
5. Share the log after reviewing it. The tweak strips query values, but check the remaining paths for any private information before sharing.

## What is still needed for the actual repair
A safe adapter needs to know which exact request fails, whether the server returns 404/410/other, and the response schema the old app expects. Once that evidence is available, implement only the affected request mapping and response conversion. Do not blindly replace `pre-5`/`pre-6` with `pre-7`: a newer API response can be structurally incompatible with the old app and cause crashes.

## API reference
Unofficial OpenAPI documentation: https://bilaalrashid.github.io/bbc-news-swift/
