package com.follow.clash.service

import com.follow.clash.common.GlobalState
import com.follow.clash.core.Core
import com.follow.clash.core.SESSION_REOPEN_DELAY_MILLIS
import com.follow.clash.service.models.SplitTrafficText
import com.follow.clash.service.models.Traffic
import com.follow.clash.service.models.speedText
import com.follow.clash.service.models.splitSpeedText
import kotlinx.coroutines.channels.awaitClose
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.callbackFlow
import kotlinx.coroutines.flow.onStart
import kotlinx.coroutines.flow.retryWhen
import java.util.concurrent.atomic.AtomicReference

internal val idleSpeedText = Traffic(up = 0, down = 0).speedText

private class WatchLost : Exception()

internal fun idleSplitSpeedText(
    proxyLabel: String,
    directLabel: String,
): SplitTrafficText = SplitTrafficText(
    proxy = "$proxyLabel $idleSpeedText",
    direct = "$directLabel $idleSpeedText",
)

/** Emits only when the text changes; the Core sends only changed samples, so an idle tunnel wakes neither side. */
internal fun splitSpeedTexts(
    proxyLabel: String,
    directLabel: String,
    watchTraffic: (Boolean, () -> Unit, (Long, Long) -> Unit) -> AutoCloseable = Core::watchTraffic,
): Flow<SplitTrafficText> =
    callbackFlow {
        val shown = AtomicReference<SplitTrafficText?>(null)
        var proxy = Traffic(up = 0, down = 0)
        var all = Traffic(up = 0, down = 0)
        fun emit() {
            val text = splitSpeedText(proxy, all, proxyLabel, directLabel)
            if (shown.getAndSet(text) != text) trySend(text)
        }
        val watchProxy = watchTraffic(true, { close(WatchLost()) }) { up, down ->
            proxy = Traffic(up, down)
            emit()
        }
        val watchAll = watchTraffic(false, { close(WatchLost()) }) { up, down ->
            all = Traffic(up, down)
            emit()
        }
        awaitClose {
            watchProxy.close()
            watchAll.close()
        }
    }.retryWhen { error, _ ->
        if (error !is WatchLost) GlobalState.log("Unable to read traffic: $error")
        delay(SESSION_REOPEN_DELAY_MILLIS)
        true
    }.onStart {
        emit(idleSplitSpeedText(proxyLabel, directLabel))
    }
