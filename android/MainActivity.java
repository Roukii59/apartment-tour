package io.github.roukii59.apartment;

import android.app.Activity;
import android.content.Intent;
import android.graphics.Color;
import android.net.Uri;
import android.os.Bundle;
import android.view.View;
import android.view.WindowManager;
import android.webkit.*;
import java.util.HashMap;
import java.util.Map;

/** Shows the game full screen. Everything is served from the app itself, so it runs without internet. */
public class MainActivity extends Activity {
    static final String HOME = "https://roukii59.github.io/apartment-tour/";
    WebView w;

    class Share {
        @JavascriptInterface public void text(String t) {
            final Intent i = new Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, t);
            runOnUiThread(() -> startActivity(Intent.createChooser(i, null)));
        }
    }

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        w = new WebView(this);
        w.setBackgroundColor(Color.rgb(16, 24, 21));
        WebSettings s = w.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);
        s.setMediaPlaybackRequiresUserGesture(false);
        s.setAllowFileAccess(false);
        s.setAllowContentAccess(false);
        w.addJavascriptInterface(new Share(), "AppShare");
        w.setWebChromeClient(new WebChromeClient());
        w.setWebViewClient(new WebViewClient() {
            @Override public WebResourceResponse shouldInterceptRequest(WebView v, WebResourceRequest r) {
                String u = r.getUrl().buildUpon().fragment(null).query(null).build().toString();
                if (!u.startsWith(HOME)) return null;
                String p = u.substring(HOME.length());
                if (p.isEmpty()) p = "index.html";
                try {
                    Map<String, String> h = new HashMap<>();
                    h.put("Cache-Control", "no-store");
                    return new WebResourceResponse(p.endsWith(".js") ? "text/javascript" : "text/html", "utf-8", 200, "OK", h, getAssets().open(p));
                } catch (Exception e) {
                    return new WebResourceResponse("text/plain", "utf-8", 404, "Not found", new HashMap<>(), null);
                }
            }
            @Override public boolean shouldOverrideUrlLoading(WebView v, WebResourceRequest r) {
                if (r.getUrl().toString().startsWith(HOME)) return false;
                try { startActivity(new Intent(Intent.ACTION_VIEW, r.getUrl())); } catch (Exception e) { }
                return true;
            }
        });
        setContentView(w);
        open(getIntent());
    }

    void open(Intent i) {
        Uri d = i == null ? null : i.getData();
        w.loadUrl(d != null && d.toString().startsWith(HOME) ? d.toString() : HOME);
    }

    @Override protected void onNewIntent(Intent i) { super.onNewIntent(i); if (i.getData() != null) open(i); }

    @Override public void onWindowFocusChanged(boolean f) {
        super.onWindowFocusChanged(f);
        if (f) w.setSystemUiVisibility(View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY | View.SYSTEM_UI_FLAG_FULLSCREEN | View.SYSTEM_UI_FLAG_HIDE_NAVIGATION
                | View.SYSTEM_UI_FLAG_LAYOUT_STABLE | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN | View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION);
    }

    @Override protected void onPause() { super.onPause(); w.onPause(); }
    @Override protected void onResume() { super.onResume(); w.onResume(); }

    @Override public void onBackPressed() {   // back closes an open panel first, then leaves the game
        w.evaluateJavascript("(()=>{const x=document.querySelector('.panel.show .x');if(x)x.click();return !!x})()", r -> { if (!"true".equals(r)) finish(); });
    }
}
