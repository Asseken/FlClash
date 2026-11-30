package com.follow.clash.service

import android.net.TrafficStats
import com.follow.clash.service.models.SplitTrafficText
import org.junit.Assert.assertEquals
import org.junit.Test

class SpeedTextReaderTest {
    private var millis = 0L
    private var bytes = 0L
    private val proxyLabel = "Proxy:"
    private val directLabel = "Direct:"
    private var coreText = idleSplitTrafficText(proxyLabel, directLabel)
    private var coreReads = 0
    private val reader = SpeedTextReader(
        uidBytes = { bytes },
        readText = { _, _ -> coreReads++; coreText },
        clock = { millis },
    )

    private fun tick(): SplitTrafficText {
        millis += 1_000
        return reader.read(proxyLabel, directLabel)
    }

    @Test
    fun `an idle tunnel stops asking the Core once its counters stay still`() {
        reader.read(proxyLabel, directLabel)
        repeat(5) { assertEquals(coreText, tick()) }

        assertEquals(2, coreReads)
    }

    @Test
    fun `moved bytes reach the notification on the next tick`() {
        reader.read(proxyLabel, directLabel)
        repeat(5) { tick() }
        val idleReads = coreReads

        bytes += 4096
        coreText = SplitTrafficText(
            proxy = "$proxyLabel 4.0KB/s↑  0B/s↓",
            direct = "$directLabel 0B/s↑  0B/s↓",
        )
        assertEquals(coreText, tick())
        assertEquals(idleReads + 1, coreReads)
    }

    @Test
    fun `a rate the Core reports a second late still shows`() {
        reader.read(proxyLabel, directLabel)
        repeat(5) { tick() }

        bytes += 4096
        assertEquals(idleSplitTrafficText(proxyLabel, directLabel), tick())
        coreText = SplitTrafficText(
            proxy = "$proxyLabel 4.0KB/s↑  0B/s↓",
            direct = "$directLabel 0B/s↑  0B/s↓",
        )
        assertEquals(coreText, tick())
    }

    @Test
    fun `a speed that is not zero keeps being read until the Core says zero`() {
        coreText = SplitTrafficText(
            proxy = "$proxyLabel 1.0KB/s↑  0B/s↓",
            direct = "$directLabel 0B/s↑  0B/s↓",
        )
        reader.read(proxyLabel, directLabel)
        repeat(3) { tick() }
        coreText = idleSplitTrafficText(proxyLabel, directLabel)
        assertEquals(coreText, tick())

        assertEquals(5, coreReads)
    }

    @Test
    fun `counters the kernel cannot give leave every read to the Core`() {
        bytes = TrafficStats.UNSUPPORTED.toLong()
        reader.read(proxyLabel, directLabel)
        repeat(5) { tick() }

        assertEquals(6, coreReads)
    }
}
