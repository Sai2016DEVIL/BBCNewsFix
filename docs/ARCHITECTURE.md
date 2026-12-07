# Architecture

## BBC News Legacy

A UIKit application built for the classic rootful ARMv7 environment. A six-tab controller
creates one feed table per section. `NSURLConnection` fetches the selected RSS endpoint,
`NSXMLParser` reads the standard RSS item fields, and a small list of dictionaries is cached
in `NSUserDefaults`. Story links open in `UIWebView`, with a Safari fallback.

The app intentionally does not download, proxy, rehost or extract article images. It does not
pretend that a legacy WebKit engine can decode every current web video format or negotiate
modern TLS configurations.

## BBC News Diagnostic

A MobileSubstrate tweak is injected only into bundle ID `uk.co.bbc.news`. It logs the original
request URL without query or fragment and the connection delegate class for three
`NSURLConnection` entry points. It does not log request bodies, cookies, credentials, response
bodies or HTTP status codes. The hook has partial coverage: an app using `NSURLSession`, a
custom networking library, or another transport may not generate log entries.

## Package layout

The root Makefile aggregates two Theos subprojects. Both target `iphone:clang:9.3:6.0` and
`armv7`, producing classic `iphoneos-arm` Debian packages. Rootless packaging is not a target.
