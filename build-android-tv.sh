
#!/usr/bin/env bash
set -euo pipefail

ROOT="android-tv"

mkdir -p "$ROOT/app/src/main/java/com/cloudgaming/tv"


plugins {
    id 'com.android.application'
    id 'org.jetbrains.kotlin.android'
}

android {
    namespace 'com.cloudgaming.tv'
    compileSdk 35

    defaultConfig {
        applicationId 'com.cloudgaming.tv'
        minSdk 23
        targetSdk 28
        versionCode 1
        versionName '1.0'
    }

    compileOptions {
        sourceCompatibility JavaVersion.VERSION_17
        targetCompatibility JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = '17'
    }
}

pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
    }
}
rootProject.name = "CloudGamingTV"
include(":app")
EOF

cat > "$ROOT/build.gradle" <<'EOF'
plugins {
    id 'com.android.application' version '8.7.3' apply false
    id 'org.jetbrains.kotlin.android' version '2.0.21' apply false
}
EOF

cat > "$ROOT/app/build.gradle" <<'EOF'
plugins {
    id 'com.android.application'
    id 'org.jetbrains.kotlin.android'
}

android {
    namespace 'com.cloudgaming.tv'
    compileSdk 35

    defaultConfig {
        applicationId 'com.cloudgaming.tv'
        minSdk 23
        targetSdk 28
        versionCode 1
        versionName '1.0'
    }
}
EOF

cat > "$ROOT/app/src/main/AndroidManifest.xml" <<'EOF'
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.INTERNET"/>

    <uses-feature
        android:name="android.software.leanback"
        android:required="false"/>

    <uses-feature
        android:name="android.hardware.touchscreen"
        android:required="false"/>

    <application
        android:theme="@android:style/Theme.Material.NoActionBar"
        android:label="Cloud Gaming PC"
        android:usesCleartextTraffic="false">

        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:screenOrientation="landscape">

            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LEANBACK_LAUNCHER"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>
        </activity>
    </application>
</manifest>
EOF

cat > "$ROOT/app/src/main/java/com/cloudgaming/tv/MainActivity.kt" <<'EOF'
package com.cloudgaming.tv

import android.app.Activity
import android.os.Bundle
import android.graphics.Color
import android.view.Gravity
import android.view.View
import android.webkit.*
import android.widget.*
import java.net.URI

class MainActivity : Activity() {

    private lateinit var browser: WebView
    private lateinit var address: EditText

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val prefs = getSharedPreferences("cloud", MODE_PRIVATE)

        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setPadding(40, 30, 40, 30)
            setBackgroundColor(Color.rgb(13, 23, 40))
        }

        val title = TextView(this).apply {
            text = "CLOUD GAMING PC"
            textSize = 30f
            setTextColor(Color.WHITE)
            gravity = Gravity.CENTER
        }

        address = EditText(this).apply {
            hint = "Enter HTTPS server URL"
            setText(prefs.getString("url", ""))
            setTextColor(Color.WHITE)
            setHintTextColor(Color.LTGRAY)
            isSingleLine = true
        }

        val connect = Button(this).apply {
            text = "CONNECT"
            setOnClickListener {
                val url = address.text.toString().trim()

                try {
                    val uri = URI(url)
                    if (uri.scheme != "https" ||
                        uri.host.isNullOrBlank()) {
                        throw IllegalArgumentException()
                    }

                    prefs.edit().putString("url", url).apply()
                    browser.loadUrl(url)

                } catch (e: Exception) {
                    Toast.makeText(
                        this@MainActivity,
                        "Enter a valid HTTPS URL",
                        Toast.LENGTH_LONG
                    ).show()
                }
            }
        }

        browser = WebView(this).apply {
            setBackgroundColor(Color.BLACK)
            isFocusable = true
            isFocusableInTouchMode = true

            settings.javaScriptEnabled = true
            settings.domStorageEnabled = true
            settings.mediaPlaybackRequiresUserGesture = false
            settings.allowFileAccess = false
            settings.allowContentAccess = false

            webViewClient = WebViewClient()
            webChromeClient = WebChromeClient()
        }

        root.addView(title)
        root.addView(address, LinearLayout.LayoutParams(-1, 70))
        root.addView(connect)
        root.addView(browser, LinearLayout.LayoutParams(-1, 0, 1f))

        setContentView(root)
        connect.requestFocus()
    }

    override fun onDestroy() {
        if (::browser.isInitialized) browser.destroy()
        super.onDestroy()
    }
}
EOF

echo "Android TV project generated successfully."
