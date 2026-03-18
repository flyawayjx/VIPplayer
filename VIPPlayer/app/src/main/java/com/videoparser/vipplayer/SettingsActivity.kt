package com.videoparser.vipplayer

import android.graphics.Color
import android.os.Bundle
import android.view.View
import android.widget.ArrayAdapter
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity
import com.google.android.material.dialog.MaterialAlertDialogBuilder
import com.videoparser.vipplayer.databinding.ActivitySettingsBinding

class SettingsActivity : AppCompatActivity() {

    private lateinit var binding: ActivitySettingsBinding
    private lateinit var sharedPreferences: android.content.SharedPreferences

    private val themes = mapOf(
        "绿色" to Color.parseColor("#4CAF50"),
        "蓝色" to Color.parseColor("#2196F3"),
        "橙色" to Color.parseColor("#FF9800"),
        "紫色" to Color.parseColor("#9C27B0"),
        "红色" to Color.parseColor("#F44336")
    )

    private val ratios = arrayOf("16:9", "4:3", "自适应")

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivitySettingsBinding.inflate(layoutInflater)
        setContentView(binding.root)

        sharedPreferences = getSharedPreferences(MainActivity.PREFS_NAME, MODE_PRIVATE)
        setupUI()
    }

    private fun setupUI() {
        // 返回按钮
        binding.btnBack.setOnClickListener {
            finish()
        }

        // 主题选择
        setupThemeSpinner()

        // 播放器比例
        setupRatioSpinner()

        // 自动播放
        val autoPlay = sharedPreferences.getBoolean(MainActivity.KEY_AUTO_PLAY, false)
        binding.switchAutoPlay.isChecked = autoPlay
        binding.switchAutoPlay.setOnCheckedChangeListener { _, isChecked ->
            sharedPreferences.edit().putBoolean(MainActivity.KEY_AUTO_PLAY, isChecked).apply()
        }

        // 全屏播放
        val fullscreen = sharedPreferences.getBoolean(MainActivity.KEY_FULLSCREEN, false)
        binding.switchFullscreen.isChecked = fullscreen
        binding.switchFullscreen.setOnCheckedChangeListener { _, isChecked ->
            sharedPreferences.edit().putBoolean(MainActivity.KEY_FULLSCREEN, isChecked).apply()
        }

        // 清除缓存
        binding.layoutClearCache.setOnClickListener {
            clearCache()
        }

        // 重置设置
        binding.layoutReset.setOnClickListener {
            resetSettings()
        }
    }

    private fun setupThemeSpinner() {
        val themeNames = themes.keys.toList()
        val currentThemeColor = sharedPreferences.getInt(MainActivity.KEY_THEME_COLOR, Color.parseColor("#4CAF50"))
        val currentThemeName = themes.entries.find { it.value == currentThemeColor }?.key ?: "绿色"

        val adapter = ArrayAdapter(this, android.R.layout.simple_spinner_item, themeNames)
        adapter.setDropDownViewResource(android.R.layout.simple_spinner_dropdown_item)
        binding.spinnerTheme.adapter = adapter
        binding.spinnerTheme.setSelection(themeNames.indexOf(currentThemeName))

        binding.spinnerTheme.onItemSelectedListener = object : android.widget.AdapterView.OnItemSelectedListener {
            override fun onItemSelected(parent: android.widget.AdapterView<*>?, view: View?, position: Int, id: Long) {
                val selectedColor = themes[themeNames[position]]
                selectedColor?.let {
                    sharedPreferences.edit().putInt(MainActivity.KEY_THEME_COLOR, it).apply()
                }
            }

            override fun onNothingSelected(parent: android.widget.AdapterView<*>?) {}
        }
    }

    private fun setupRatioSpinner() {
        val adapter = ArrayAdapter(this, android.R.layout.simple_spinner_item, ratios)
        adapter.setDropDownViewResource(android.R.layout.simple_spinner_dropdown_item)
        binding.spinnerRatio.adapter = adapter
        binding.spinnerRatio.setSelection(0) // 默认16:9

        binding.spinnerRatio.onItemSelectedListener = object : android.widget.AdapterView.OnItemSelectedListener {
            override fun onItemSelected(parent: android.widget.AdapterView<*>?, view: android.view.View?, position: Int, id: Long) {
                // 保存比例设置
                sharedPreferences.edit().putInt("player_ratio", position).apply()
            }

            override fun onNothingSelected(parent: android.widget.AdapterView<*>?) {}
        }
    }

    private fun clearCache() {
        MaterialAlertDialogBuilder(this)
            .setTitle("清除缓存")
            .setMessage("确定要清除WebView缓存吗？")
            .setPositiveButton("确定") { _, _ ->
                try {
                    deleteCache()
                    binding.tvCacheSize.text = "0 MB"
                    Toast.makeText(this, R.string.clear_cache_success, Toast.LENGTH_SHORT).show()
                } catch (e: Exception) {
                    Toast.makeText(this, R.string.failed, Toast.LENGTH_SHORT).show()
                }
            }
            .setNegativeButton("取消", null)
            .show()
    }

    private fun resetSettings() {
        MaterialAlertDialogBuilder(this)
            .setTitle(R.string.reset_confirm)
            .setMessage("这将清除所有自定义设置并恢复默认值")
            .setPositiveButton(R.string.confirm) { _, _ ->
                sharedPreferences.edit().clear().apply()
                Toast.makeText(this, R.string.settings_reset, Toast.LENGTH_SHORT).show()
                recreate()
            }
            .setNegativeButton(R.string.cancel, null)
            .show()
    }

    override fun onResume() {
        super.onResume()
        updateCacheSize()
    }

    private fun updateCacheSize() {
        try {
            val cacheDir = cacheDir
            val size = getFolderSize(cacheDir)
            binding.tvCacheSize.text = formatSize(size)
        } catch (e: Exception) {
            binding.tvCacheSize.text = "0 MB"
        }
    }

    private fun getFolderSize(folder: java.io.File): Long {
        var size = 0L
        if (folder.isDirectory) {
            folder.listFiles()?.forEach { file ->
                size += if (file.isDirectory) {
                    getFolderSize(file)
                } else {
                    file.length()
                }
            }
        }
        return size
    }

    private fun formatSize(size: Long): String {
        return when {
            size < 1024 -> "$size B"
            size < 1024 * 1024 -> "${size / 1024} KB"
            else -> "${size / (1024 * 1024)} MB"
        }
    }
}
