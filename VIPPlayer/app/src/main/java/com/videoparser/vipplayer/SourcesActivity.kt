package com.videoparser.vipplayer

import android.os.Bundle
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.ArrayAdapter
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity
import androidx.recyclerview.widget.LinearLayoutManager
import androidx.recyclerview.widget.RecyclerView
import com.google.android.material.dialog.MaterialAlertDialogBuilder
import com.google.android.material.textfield.TextInputEditText
import com.videoparser.vipplayer.databinding.ActivitySourcesBinding
import com.videoparser.vipplayer.databinding.DialogAddSourceBinding
import com.videoparser.vipplayer.databinding.ItemSourceBinding

class SourcesActivity : AppCompatActivity() {

    private lateinit var binding: ActivitySourcesBinding
    private lateinit var sharedPreferences: android.content.SharedPreferences
    private lateinit var adapter: SourceAdapter
    private var sources = mutableListOf<VideoSource>()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivitySourcesBinding.inflate(layoutInflater)
        setContentView(binding.root)

        sharedPreferences = getSharedPreferences(MainActivity.PREFS_NAME, MODE_PRIVATE)
        sources = loadSources().toMutableList()

        setupRecyclerView()

        binding.btnBack.setOnClickListener {
            finish()
        }

        binding.btnAdd.setOnClickListener {
            showAddSourceDialog()
        }
    }

    private fun setupRecyclerView() {
        adapter = SourceAdapter(sources) { position, action ->
            when (action) {
                "edit" -> showEditSourceDialog(position)
                "delete" -> deleteSource(position)
            }
        }
        binding.recyclerView.apply {
            layoutManager = LinearLayoutManager(this@SourcesActivity)
            adapter = this@SourcesActivity.adapter
        }
    }

    private fun showAddSourceDialog() {
        val dialogBinding = DialogAddSourceBinding.inflate(layoutInflater)

        MaterialAlertDialogBuilder(this)
            .setTitle(R.string.add_source)
            .setView(dialogBinding.root)
            .setPositiveButton(R.string.save) { _, _ ->
                val name = dialogBinding.etSourceName.text?.toString()?.trim()
                val url = dialogBinding.etSourceUrl.text?.toString()?.trim()

                if (name.isNullOrEmpty() || url.isNullOrEmpty()) {
                    Toast.makeText(this, "请填写完整信息", Toast.LENGTH_SHORT).show()
                    return@setPositiveButton
                }

                sources.add(VideoSource(name, url))
                saveSources()
                adapter.notifyDataSetChanged()
                Toast.makeText(this, R.string.success, Toast.LENGTH_SHORT).show()
            }
            .setNegativeButton(R.string.cancel, null)
            .show()
    }

    private fun showEditSourceDialog(position: Int) {
        val source = sources[position]
        val dialogBinding = DialogAddSourceBinding.inflate(layoutInflater)

        dialogBinding.etSourceName.setText(source.name)
        dialogBinding.etSourceUrl.setText(source.url)

        MaterialAlertDialogBuilder(this)
            .setTitle("编辑解析源")
            .setView(dialogBinding.root)
            .setPositiveButton(R.string.save) { _, _ ->
                val name = dialogBinding.etSourceName.text?.toString()?.trim()
                val url = dialogBinding.etSourceUrl.text?.toString()?.trim()

                if (name.isNullOrEmpty() || url.isNullOrEmpty()) {
                    Toast.makeText(this, "请填写完整信息", Toast.LENGTH_SHORT).show()
                    return@setPositiveButton
                }

                sources[position] = VideoSource(name, url)
                saveSources()
                adapter.notifyDataSetChanged()
                Toast.makeText(this, R.string.success, Toast.LENGTH_SHORT).show()
            }
            .setNegativeButton(R.string.cancel, null)
            .show()
    }

    private fun deleteSource(position: Int) {
        MaterialAlertDialogBuilder(this)
            .setTitle(R.string.delete_confirm)
            .setPositiveButton(R.string.confirm) { _, _ ->
                sources.removeAt(position)
                saveSources()
                adapter.notifyDataSetChanged()
                Toast.makeText(this, R.string.success, Toast.LENGTH_SHORT).show()
            }
            .setNegativeButton(R.string.cancel, null)
            .show()
    }

    private fun loadSources(): List<VideoSource> {
        val json = sharedPreferences.getString(MainActivity.KEY_SOURCES, null)
        return if (json != null) {
            try {
                val type = object : com.google.gson.reflect.TypeToken<List<VideoSource>>() {}.type
                com.google.gson.Gson().fromJson(json, type) ?: MainActivity.DEFAULT_SOURCES
            } catch (e: Exception) {
                MainActivity.DEFAULT_SOURCES
            }
        } else {
            MainActivity.DEFAULT_SOURCES
        }
    }

    private fun saveSources() {
        val json = com.google.gson.Gson().toJson(sources)
        sharedPreferences.edit().putString(MainActivity.KEY_SOURCES, json).apply()
    }
}

class SourceAdapter(
    private val sources: List<VideoSource>,
    private val onItemClick: (Int, String) -> Unit
) : RecyclerView.Adapter<SourceAdapter.ViewHolder>() {

    inner class ViewHolder(private val binding: ItemSourceBinding) : RecyclerView.ViewHolder(binding.root) {
        fun bind(source: VideoSource, position: Int) {
            binding.tvSourceName.text = source.name
            binding.tvSourceUrl.text = source.url

            binding.btnEdit.setOnClickListener {
                onItemClick(position, "edit")
            }

            binding.btnDelete.setOnClickListener {
                onItemClick(position, "delete")
            }
        }
    }

    override fun onCreateViewHolder(parent: ViewGroup, viewType: Int): ViewHolder {
        val binding = ItemSourceBinding.inflate(LayoutInflater.from(parent.context), parent, false)
        return ViewHolder(binding)
    }

    override fun onBindViewHolder(holder: ViewHolder, position: Int) {
        holder.bind(sources[position], position)
    }

    override fun getItemCount(): Int = sources.size
}
