# Known limitations — 1.4.0

- The standalone reader consumes public BBC RSS feeds. Feed availability and TLS compatibility on iOS 6/7 still require hardware testing.
- Article pages use UIWebView. Modern BBC pages and embedded video may not render or play on iOS 6/7.
- The diagnostic tweak observes common NSURLConnection and NSURLSession request paths, including completion-handler and synchronous calls. Delegate callback coverage is not guaranteed for every third-party networking implementation.
- Diagnostic logs are stored at `Library/Logs/BBCNewsFix.log` inside the BBC News app container. Query values, cookies, credentials, request bodies and response bodies are not logged.
- The original BBC News 3.9.1 app's API is **not yet repaired**. A safe compatibility adapter requires the actual failing endpoint paths, status codes and expected response format from the installed app.
- No `.deb` has been compiled here. The source has only been statically validated; compilation and device testing remain for the user.
