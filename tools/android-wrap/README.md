# The real game as an Android app (offline, for trying on a phone)
A plain Activity with a WebView; every request to https://stairbound.local/ is answered from the app's own files (no internet permission).
Paths in the scripts are the workshop's (/tmp/play, /tmp/sdk with build-tools 35 and platform 35). Order: copy `apps/web-client/public` and index.html to www, `build-web.mjs`, `shrink.py`, `apk.sh`.
The key is a throwaway one and is never committed: a real release needs its own key.
