package com.videoparser.vipplayer

import android.content.Intent
import android.graphics.Color
import android.os.Bundle
import android.view.KeyEvent
import android.view.View
import android.webkit.WebChromeClient
import android.webkit.WebSettings
import android.webkit.WebView
import android.webkit.WebViewClient
import android.widget.ArrayAdapter
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity
import androidx.core.content.ContextCompat
import com.google.android.material.chip.Chip
import com.google.android.material.dialog.MaterialAlertDialogBuilder
import com.google.android.material.textfield.TextInputEditText
import com.videoparser.vipplayer.databinding.ActivityMainBinding

class MainActivity : AppCompatActivity() {

    private lateinit var binding: ActivityMainBinding
    private lateinit var sharedPreferences: android.content.SharedPreferences
    private var currentSourceIndex = 0

    companion object {
        const val PREFS_NAME = "VIPPlayerPrefs"
        const val KEY_THEME_COLOR = "theme_color"
        const val KEY_SOURCES = "parse_sources"
        const val KEY_CURRENT_SOURCE = "current_source"
        const val KEY_AUTO_PLAY = "auto_play"
        const val KEY_FULLSCREEN = "fullscreen_play"

        // 默认解析源
        val DEFAULT_SOURCES = listOf(
            VideoSource("线路0", "https://video.isyour.love/player/getplayer?url="),
            VideoSource("线路88", "https://jx.hls.one/?url="),
            VideoSource("线路99", "https://jx.nnxv.cn/tv.php?url="),
            VideoSource("线路1", "https://www.ckplayer.vip/jiexi/?url="),
            VideoSource("线路2", "https://jx.jsonplayer.com/player/?url="),
            VideoSource("线路3", "https://jx.aidouer.net/?url="),
            VideoSource("线路4", "https://jx.playerjy.com/?url="),
            VideoSource("线路5", "https://jx.yparse.com/index.php?url="),
            VideoSource("线路6", "https://www.8090g.cn/?url="),
            VideoSource("线路7", "https://www.pouyun.com/?url="),
            VideoSource("线路8", "https://jx.xmflv.com/?url="),
            VideoSource("线路9", "https://43.240.74.102:4433?url="),
            VideoSource("线路10", "https://api.okjx.cc:3389/jx.php?url="),
            VideoSource("线路11", "https://okjx.cc/?url="),
            VideoSource("线路12", "https://im1907.top/?jx=")
        )
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivityMainBinding.inflate(layoutInflater)
        setContentView(binding.root)

        sharedPreferences = getSharedPreferences(PREFS_NAME, MODE_PRIVATE)
        currentSourceIndex = sharedPreferences.getInt(KEY_CURRENT_SOURCE, 0)

        setupWebView()
        setupUI()
        handleIntent(intent)
        applyTheme()
    }

    private fun setupWebView() {
        val webView = binding.webView
        webView.settings.apply {
            javaScriptEnabled = true
            domStorageEnabled = true
            mediaPlaybackRequiresUserGesture = false
            mixedContentMode = WebSettings.MIXED_CONTENT_ALWAYS_ALLOW
            cacheMode = WebSettings.LOAD_DEFAULT
            setSupportZoom(true)
            builtInZoomControls = true
            displayZoomControls = false
        }

        webView.webChromeClient = object : WebChromeClient() {
            override fun onProgressChanged(view: WebView?, newProgress: Int) {
                super.onProgressChanged(view, newProgress)
                binding.progressBar.visibility = if (newProgress < 100) View.VISIBLE else View.GONE
            }
        }

        webView.webViewClient = object : WebViewClient() {
            override fun onPageFinished(view: WebView?, url: String?) {
                super.onPageFinished(view, url)
                binding.tvHint.visibility = View.GONE
                binding.progressBar.visibility = View.GONE
            }
        }
    }

    private fun setupUI() {
        val sources = loadSources()
        setupSpinner(sources)
        setupChipGroup(sources)

        // 播放按钮
        binding.btnPlay.setOnClickListener {
            playVideo()
        }

        // 清空按钮
        binding.btnClear.setOnClickListener {
            binding.etVideoUrl.text?.clear()
            binding.webView.loadUrl("about:blank")
            binding.tvHint.visibility = View.VISIBLE
        }

        // 搜索框回车监听
        binding.etVideoUrl.setOnKeyListener { _, keyCode, event ->
            if (keyCode == KeyEvent.KEYCODE_ENTER && event.action == KeyEvent.ACTION_DOWN) {
                playVideo()
                true
            } else false
        }

        // 搜索框清除按钮
        binding.tilVideoUrl.setEndIconOnClickListener {
            binding.etVideoUrl.text?.clear()
        }

        // 设置按钮
        binding.btnSettings.setOnClickListener {
            startActivity(Intent(this, SettingsActivity::class.java))
        }

        // 管理解析源按钮
        binding.btnManageSources.setOnClickListener {
            startActivity(Intent(this, SourcesActivity::class.java))
        }
    }

    private fun setupSpinner(sources: List<VideoSource>) {
        val adapter = ArrayAdapter(
            this,
            android.R.layout.simple_spinner_item,
            sources.map { it.name }
        )
        adapter.setDropDownViewResource(android.R.layout.simple_spinner_dropdown_item)
        binding.spinnerSources.adapter = adapter
        binding.spinnerSources.setSelection(currentSourceIndex)

        binding.spinnerSources.onItemSelectedListener = object : android.widget.AdapterView.OnItemSelectedListener {
            override fun onItemSelected(parent: android.widget.AdapterView<*>?, view: android.view.View?, position: Int, id: Long) {
                currentSourceIndex = position
                updateCurrentSourceDisplay(sources[position])
            }

            override fun onNothingSelected(parent: android.widget.AdapterView<*>?) {}
        }
    }

    private fun setupChipGroup(sources: List<VideoSource>) {
        binding.chipGroup.removeAllViews()

        sources.forEachIndexed { index, source ->
            val chip = Chip(this).apply {
                text = source.name
                isCheckable = true
                setChipBackgroundColorResource(R.color.chip_background_selector)
                chipStrokeColor = ContextCompat.getColorStateList(context, R.color.chip_stroke_selector)
                setTextColor(ContextCompat.getColorStateList(context, R.color.chip_text_selector))

                setOnCheckedChangeListener { _, isChecked ->
                    if (isChecked) {
                        binding.spinnerSources.setSelection(index)
                    }
                }
            }
            binding.chipGroup.addView(chip)
        }

        binding.chipGroup.check(binding.chipGroup.getChildAt(currentSourceIndex).id)
    }

    private fun playVideo() {
        val url = binding.etVideoUrl.text?.toString()?.trim()
        if (url.isNullOrEmpty()) {
            Toast.makeText(this, R.string.please_input_url, R.drawable.toast_error).show()
            return
        }

        val sources = loadSources()
        if (currentSourceIndex >= sources.size) {
            currentSourceIndex = 0
        }

        val source = sources[currentSourceIndex]
        val fullUrl = source.url + url

        binding.webView.loadUrl(fullUrl)
        binding.tvHint.visibility = View.GONE
        binding.progressBar.visibility = View.VISIBLE
    }

    private fun updateCurrentSourceDisplay(source: VideoSource) {
        binding.tvCurrentSource.text = "当前线路: ${source.name}"
        sharedPreferences.edit().putInt(KEY_CURRENT_SOURCE, currentSourceIndex).apply()
    }

    private fun loadSources(): List<VideoSource> {
        val json = sharedPreferences.getString(KEY_SOURCES, null)
        return if (json != null) {
            try {
                val type = object : com.google.gson.reflect.TypeToken<List<VideoSource>>() {}.type
                com.google.gson.Gson().fromJson(json, type) ?: DEFAULT_SOURCES
            } catch (e: Exception) {
                DEFAULT_SOURCES
            }
        } else {
            DEFAULT_SOURCES
        }
    }

    private fun applyTheme() {
        val themeColor = sharedPreferences.getInt(KEY_THEME_COLOR, Color.parseColor("#4CAF50"))
        val colorRes = when (themeColor) {
            Color.parseColor("#2196F3") -> R.color.blue_primary
            Color.parseColor("#FF9800") -> R.color.orange_primary
            Color.parseColor("#9C27B0") -> R.color.purple_primary
            else -> R.color.primary_color
        }
        window.statusBarColor = themeColor
    }

    private fun handleIntent(intent: Intent?) {
        intent?.let {
            if (it.action == Intent.ACTION_VIEW) {
                val url = it.data?.toString()
                if (!url.isNullOrEmpty()) {
                    binding.etVideoUrl.setText(url)
                    if (sharedPreferences.getBoolean(KEY_AUTO_PLAY, false)) {
                        playVideo()
                    }
                }
            }
        }
    }

    override fun onNewIntent(intent: Intent?) {
        super.onNewIntent(intent)
        handleIntent(intent)
    }

    override fun onResume() {
        super.onResume()
        val sources = loadSources()
        setupSpinner(sources)
        setupChipGroup(sources)
    }

    override fun onDestroy() {
        binding.webView.destroy()
        super.onDestroy()
    }
}

// 扩展函数
fun Toast.show(message: String, iconResId: Int) {
    Toast.makeText(this.context, message, Toast.LENGTH_SHORT).show()
}

data class VideoSource(
    val name: String,
    val url: String
) : java.io.Serializable
