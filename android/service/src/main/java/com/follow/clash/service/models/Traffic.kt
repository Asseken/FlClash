package com.follow.clash.service.models

data class Traffic(
    val up: Long,
    val down: Long,
)

private val Long.formatBytes: String
    get() {
        val units = arrayOf("B", "KB", "MB", "GB", "TB")
        var value = toDouble()
        var unit = 0
        while (value >= 1024 && unit < units.lastIndex) {
            value /= 1024
            unit++
        }
        return if (unit == 0) {
            "${value.toLong()}${units[unit]}"
        } else {
            "%.1f${units[unit]}".format(value)
        }
    }

val Traffic.speedText: String
    get() = "${up.formatBytes}/s↑  ${down.formatBytes}/s↓"

data class SplitTrafficText(
    val proxy: String,
    val direct: String,
)

// The Core samples these counters separately, so the direct share may be negative.
fun directTrafficOf(all: Traffic, proxy: Traffic): Traffic = Traffic(
    up = (all.up - proxy.up).coerceAtLeast(0),
    down = (all.down - proxy.down).coerceAtLeast(0),
)

fun splitSpeedText(
    proxy: Traffic,
    all: Traffic,
    proxyLabel: String,
    directLabel: String,
): SplitTrafficText = SplitTrafficText(
    proxy = "$proxyLabel ${proxy.speedText}",
    direct = "$directLabel ${directTrafficOf(all, proxy).speedText}",
)
