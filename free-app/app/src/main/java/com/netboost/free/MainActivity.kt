package com.netboost.free

import android.app.Activity
import android.content.Context
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.os.Bundle
import android.view.Gravity
import android.view.ViewGroup
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import java.net.HttpURLConnection
import java.net.URL
import java.util.concurrent.Executors

class MainActivity : Activity() {
    private lateinit var connectivity: ConnectivityManager
    private lateinit var status: TextView
    private lateinit var networkType: TextView
    private lateinit var details: TextView
    private lateinit var testResult: TextView
    private val worker = Executors.newSingleThreadExecutor()

    private val callback = object : ConnectivityManager.NetworkCallback() {
        override fun onAvailable(network: Network) = runOnUiThread { refreshNetwork() }
        override fun onLost(network: Network) = runOnUiThread { refreshNetwork() }
        override fun onCapabilitiesChanged(network: Network, caps: NetworkCapabilities) =
            runOnUiThread { refreshNetwork() }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        connectivity = getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
        buildUi()
        refreshNetwork()
        connectivity.registerDefaultNetworkCallback(callback)
    }

    private fun buildUi() {
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(28, 48, 28, 28)
            setBackgroundColor(0xFF0B1220.toInt())
        }
        fun text(value: String, size: Float, color: Int, bold: Boolean = false): TextView =
            TextView(this).apply {
                text = value
                textSize = size
                setTextColor(color)
                if (bold) setTypeface(typeface, android.graphics.Typeface.BOLD)
                setPadding(0, 8, 0, 8)
            }

        root.addView(text("NETBOOST", 29f, 0xFFFFFFFF.toInt(), true))
        root.addView(text("FREE  •  NETWORK DIAGNOSTICS", 12f, 0xFF49D6C5.toInt(), true))
        status = text("Checking connection…", 21f, 0xFFFFFFFF.toInt(), true)
        root.addView(status)
        val card = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(20, 18, 20, 18)
            setBackgroundColor(0xFF172338.toInt())
        }
        networkType = text("Network: —", 17f, 0xFFFFFFFF.toInt(), true)
        details = text("Internet validation: —", 14f, 0xFFB9C7D9.toInt())
        card.addView(networkType)
        card.addView(details)
        root.addView(card, LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT).apply {
            topMargin = 18
        })

        root.addView(text("Connection check", 19f, 0xFFFFFFFF.toInt(), true).apply {
            setPadding(0, 26, 0, 4)
        })
        root.addView(text(
            "Run a one-time test to a public connectivity endpoint. It uses a small amount of internet data and does not route your traffic through a VPN or proxy.",
            13f, 0xFFB9C7D9.toInt()
        ))
        val testButton = Button(this).apply {
            text = "Run connection test"
            setOnClickListener { runDiagnostic() }
        }
        root.addView(testButton)
        testResult = text("No test has been run.", 14f, 0xFF49D6C5.toInt())
        root.addView(testResult)
        root.addView(text(
            "Important: NETBOOST Free does not combine Wi-Fi and mobile data or create extra bandwidth. Real multi-link bonding requires a remote relay. This free edition monitors your connection and helps diagnose problems.",
            12f, 0xFF8FA2BA.toInt()
        ).apply { setPadding(0, 24, 0, 0) })
        root.addView(text("No account • No VPS • No subscription", 12f, 0xFF49D6C5.toInt(), true).apply {
            gravity = Gravity.CENTER
            setPadding(0, 22, 0, 0)
        })
        setContentView(root)
    }

    private fun refreshNetwork() {
        val network = connectivity.activeNetwork
        val caps = network?.let(connectivity::getNetworkCapabilities)
        if (caps == null) {
            status.text = "No active network"
            networkType.text = "Network: unavailable"
            details.text = "Internet validation: not connected"
            return
        }
        val type = when {
            caps.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) -> "Wi-Fi"
            caps.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) -> "Mobile data"
            caps.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET) -> "Ethernet"
            caps.hasTransport(NetworkCapabilities.TRANSPORT_BLUETOOTH) -> "Bluetooth"
            else -> "Other network"
        }
        val validated = caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED)
        val metered = !caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_NOT_METERED)
        val down = caps.linkDownstreamBandwidthKbps
        val up = caps.linkUpstreamBandwidthKbps
        status.text = if (validated) "Internet available" else "Network connected — internet not verified"
        networkType.text = "Network: $type"
        details.text = "Internet validated: ${if (validated) "Yes" else "No"}\n" +
            "Metered connection: ${if (metered) "Yes / may use data" else "No / reported unmetered"}\n" +
            "Android-reported link estimate: ↓ $down Kbps  •  ↑ $up Kbps"
    }

    private fun runDiagnostic() {
        testResult.text = "Testing…"
        worker.execute {
            val start = System.nanoTime()
            val message = try {
                val connection = (URL("https://connectivitycheck.gstatic.com/generate_204").openConnection() as HttpURLConnection).apply {
                    connectTimeout = 5000
                    readTimeout = 5000
                    requestMethod = "GET"
                    instanceFollowRedirects = false
                }
                val code = try { connection.responseCode } finally { connection.disconnect() }
                val elapsed = (System.nanoTime() - start) / 1_000_000
                if (code == 204) "Internet test passed • ${elapsed} ms response time"
                else "Endpoint responded with HTTP $code • ${elapsed} ms"
            } catch (e: Exception) {
                "Test failed: ${e.javaClass.simpleName}. Check signal, data balance, or captive portal."
            }
            runOnUiThread { testResult.text = message }
        }
    }

    override fun onDestroy() {
        try { connectivity.unregisterNetworkCallback(callback) } catch (_: Exception) { }
        worker.shutdownNow()
        super.onDestroy()
    }
}
