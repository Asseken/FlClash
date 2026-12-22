package com.follow.clash.service

import com.follow.clash.service.models.SplitTrafficText
import com.follow.clash.service.models.Traffic
import com.follow.clash.service.models.splitSpeedText
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.flow.toList
import kotlinx.coroutines.launch
import kotlinx.coroutines.test.advanceTimeBy
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertEquals
import org.junit.Test

@OptIn(ExperimentalCoroutinesApi::class)
class TrafficMeterTest {
    private val proxyLabel = "Proxy:"
    private val directLabel = "Direct:"

    private class FakeWatch {
        var opened = 0
        var closed = 0
        var proxySample: ((Long, Long) -> Unit)? = null
        var allSample: ((Long, Long) -> Unit)? = null
        var lose: (() -> Unit)? = null

        fun open(
            onlyProxy: Boolean,
            onLost: () -> Unit,
            onTraffic: (Long, Long) -> Unit,
        ): AutoCloseable {
            opened++
            lose = onLost
            if (onlyProxy) {
                proxySample = onTraffic
            } else {
                allSample = onTraffic
            }
            return AutoCloseable { closed++ }
        }
    }

    private fun expected(proxy: Traffic, all: Traffic) = splitSpeedText(
        proxy = proxy,
        all = all,
        proxyLabel = proxyLabel,
        directLabel = directLabel,
    )

    private fun idleText() = idleSplitSpeedText(proxyLabel, directLabel)

    @Test
    fun `the direct line is what the proxy line leaves over`() = runTest {
        val watch = FakeWatch()
        val texts = mutableListOf<SplitTrafficText>()
        val collecting = launch { splitSpeedTexts(proxyLabel, directLabel, watch::open).toList(texts) }
        runCurrent()

        watch.proxySample!!(1024, 0)
        watch.allSample!!(2048, 0)
        runCurrent()

        assertEquals(
            expected(proxy = Traffic(1024, 0), all = Traffic(2048, 0)),
            texts.last(),
        )
        collecting.cancel()
        runCurrent()
        assertEquals(2 to 2, watch.opened to watch.closed)
    }

    @Test
    fun `only a changed split reaches the notification`() = runTest {
        val watch = FakeWatch()
        val texts = mutableListOf<SplitTrafficText>()
        val collecting = launch { splitSpeedTexts(proxyLabel, directLabel, watch::open).toList(texts) }
        runCurrent()

        watch.proxySample!!(0, 0)
        watch.allSample!!(0, 0)
        watch.proxySample!!(0, 0)
        watch.allSample!!(0, 0)
        runCurrent()

        assertEquals(listOf(idleText(), idleText()), texts)
        collecting.cancel()
    }

    @Test
    fun `a watch the Core drops reopens a second later`() = runTest {
        val watch = FakeWatch()
        val collecting = launch { splitSpeedTexts(proxyLabel, directLabel, watch::open).collect {} }
        runCurrent()

        watch.lose!!()
        runCurrent()
        assertEquals(2 to 2, watch.opened to watch.closed)
        advanceTimeBy(999)
        runCurrent()
        assertEquals(2, watch.opened)
        advanceTimeBy(1)
        runCurrent()
        assertEquals(4, watch.opened)
        collecting.cancel()
    }
}
