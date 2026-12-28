package com.stairbound.play;
import android.app.Activity; import android.content.res.AssetFileDescriptor; import android.graphics.Color; import android.os.Build; import android.os.Bundle; import android.view.*; import android.webkit.*; import java.io.*; import java.util.*;
// The whole game lives inside the app: every request to https://stairbound.local/ is answered from the app's own files. No internet permission.
public class Main extends Activity {
  private WebView web;
  private static final Map<String, String> TYPE = new HashMap<>();
  static { String[] t = {"html", "text/html", "js", "text/javascript", "mjs", "text/javascript", "css", "text/css", "json", "application/json", "webp", "image/webp", "png", "image/png", "jpg", "image/jpeg", "svg", "image/svg+xml", "mp3", "audio/mpeg", "ogg", "audio/ogg", "m4a", "audio/mp4", "webm", "video/webm", "mp4", "video/mp4", "woff2", "font/woff2", "woff", "font/woff"}; for (int i = 0; i < t.length; i += 2) TYPE.put(t[i], t[i + 1]); }
  @Override protected void onCreate(Bundle b) {
    super.onCreate(b); requestWindowFeature(Window.FEATURE_NO_TITLE);
    getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
    if (Build.VERSION.SDK_INT >= 28) { WindowManager.LayoutParams p = getWindow().getAttributes(); p.layoutInDisplayCutoutMode = WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES; getWindow().setAttributes(p); }
    web = new WebView(this); web.setBackgroundColor(Color.rgb(7, 13, 28)); web.setOverScrollMode(View.OVER_SCROLL_NEVER); web.setLongClickable(false); web.setOnLongClickListener(v -> true); web.setHapticFeedbackEnabled(false);
    WebSettings s = web.getSettings(); s.setJavaScriptEnabled(true); s.setDomStorageEnabled(true); s.setMediaPlaybackRequiresUserGesture(false); s.setAllowFileAccess(false); s.setAllowContentAccess(false); s.setTextZoom(100); s.setUseWideViewPort(true); s.setLoadWithOverviewMode(true);
    web.setWebChromeClient(new WebChromeClient());
    web.setWebViewClient(new WebViewClient() {
      @Override public WebResourceResponse shouldInterceptRequest(WebView v, WebResourceRequest r) { return answer(r); }
      @Override public boolean shouldOverrideUrlLoading(WebView v, WebResourceRequest r) { return !"stairbound.local".equals(r.getUrl().getHost()); }
      @Override public boolean onRenderProcessGone(WebView v, RenderProcessGoneDetail d) { recreate(); return true; }
    });
    setContentView(web); full(); web.loadUrl("https://stairbound.local/index.html");
  }
  private static WebResourceResponse none() { return new WebResourceResponse("text/plain", "utf-8", 404, "Not Found", new HashMap<>(), new ByteArrayInputStream(new byte[0])); }
  private WebResourceResponse answer(WebResourceRequest r) {
    if (!"stairbound.local".equals(r.getUrl().getHost())) return none();
    String p = r.getUrl().getPath(); if (p == null || p.equals("/")) p = "/index.html"; if (p.contains("..")) return none(); p = "www" + p;
    String e = p.substring(p.lastIndexOf('.') + 1).toLowerCase(Locale.ROOT), m = TYPE.containsKey(e) ? TYPE.get(e) : "application/octet-stream";
    Map<String, String> h = new HashMap<>(); h.put("Cache-Control", "no-cache"); h.put("Access-Control-Allow-Origin", "*"); h.put("Accept-Ranges", "bytes");
    try {
      String range = null; for (Map.Entry<String, String> x : r.getRequestHeaders().entrySet()) if (x.getKey().equalsIgnoreCase("range")) range = x.getValue();
      InputStream in = getAssets().open(p); long n = -1; try (AssetFileDescriptor d = getAssets().openFd(p)) { n = d.getLength(); } catch (IOException ignored) { }
      if (range != null && n > 0 && range.startsWith("bytes=")) { // sound and film ask for pieces
        String[] q = range.substring(6).split("-", 2); long a = q[0].isEmpty() ? n - Long.parseLong(q[1]) : Long.parseLong(q[0]), z = q[0].isEmpty() || q[1].isEmpty() ? n - 1 : Math.min(n - 1, Long.parseLong(q[1])); long left = a; while (left > 0) { long k = in.skip(left); if (k <= 0) break; left -= k; }
        h.put("Content-Range", "bytes " + a + "-" + z + "/" + n); h.put("Content-Length", String.valueOf(z - a + 1)); return new WebResourceResponse(m, null, 206, "Partial Content", h, in);
      }
      if (n >= 0) h.put("Content-Length", String.valueOf(n));
      return new WebResourceResponse(m, m.startsWith("text") || m.endsWith("json") ? "utf-8" : null, 200, "OK", h, in);
    } catch (IOException x) { return none(); }
  }
  private void full() { getWindow().getDecorView().setSystemUiVisibility(View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY | View.SYSTEM_UI_FLAG_FULLSCREEN | View.SYSTEM_UI_FLAG_HIDE_NAVIGATION | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN | View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION | View.SYSTEM_UI_FLAG_LAYOUT_STABLE); }
  @Override public void onWindowFocusChanged(boolean f) { super.onWindowFocusChanged(f); if (f) full(); }
  @Override protected void onPause() { super.onPause(); web.onPause(); web.pauseTimers(); }
  @Override protected void onResume() { super.onResume(); web.resumeTimers(); web.onResume(); full(); }
  @Override protected void onDestroy() { web.destroy(); super.onDestroy(); }
  @Override public void onBackPressed() { moveTaskToBack(true); }
}
