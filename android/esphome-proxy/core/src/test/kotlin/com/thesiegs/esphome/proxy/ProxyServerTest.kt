package com.thesiegs.esphome.proxy

import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.IOException
import java.net.Socket
import java.util.concurrent.CopyOnWriteArrayList
import java.util.concurrent.LinkedBlockingQueue
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicBoolean

/** The real server on loopback, driven by [TestClient]. */
class ProxyServerTest {
    private val identity = ProxyIdentity("wall-tablet", "Wall tablet", mac = 0x02AABBCCDDEEL)
    private val subscribedEvents = LinkedBlockingQueue<Boolean>()
    private val clientCounts = LinkedBlockingQueue<Int>()
    private val logs = CopyOnWriteArrayList<String>()
    private val listener = object : ProxyServer.Listener {
        override fun onSubscribedChanged(subscribed: Boolean) { subscribedEvents.put(subscribed) }
        override fun onClientsChanged(count: Int) { clientCounts.put(count) }
    }
    private var server: ProxyServer? = null

    @After
    fun tearDown() { server?.stop() }

    private fun startServer(psk: ByteArray?): Int {
        val s = ProxyServer(identity.copy(encrypted = psk != null), psk, port = 0, listener = listener)
        server = s
        return s.start()
    }

    /** A plaintext server with short keepalive windows, so the ping tests take well under a second each. */
    private fun startPingServer(): Int {
        val s = ProxyServer(identity, null, port = 0, listener = listener,
            pingAfterQuietMs = QUIET_MS, pingReplyWindowMs = WINDOW_MS, log = { logs += it })
        server = s
        return s.start()
    }

    /** Connects and says hello; the server counts the client once it's accepted. */
    private fun hello(socket: Socket): TestClient {
        socket.soTimeout = 5000
        val c = TestClient(socket, null)
        c.send(HelloRequest("test", 1, 12).encode())
        c.receive(MessageType.HELLO_RESPONSE)
        assertEquals(1, clientCounts.poll(5, TimeUnit.SECONDS))
        return c
    }

    private fun runClient(psk: ByteArray?) {
        val port = startServer(psk)
        Socket("127.0.0.1", port).use { socket ->
            socket.soTimeout = 5000
            val c = TestClient(socket, psk)
            assertTrue(c.handshake())
            c.send(HelloRequest("test", 1, 12).encode())
            c.send(ApiMessage(MessageType.AUTHENTICATION_REQUEST))
            assertEquals("wall-tablet", HelloResponse.decode(c.receive(MessageType.HELLO_RESPONSE).payload).name)
            c.send(ApiMessage(MessageType.DEVICE_INFO_REQUEST))
            val info = DeviceInfoResponse.decode(c.receive(MessageType.DEVICE_INFO_RESPONSE).payload)
            assertEquals(psk != null, info.apiEncryptionSupported)

            c.send(ApiMessage(MessageType.SUBSCRIBE_BLUETOOTH_LE_ADVERTISEMENTS_REQUEST, ProtoWriter().uint32(1, 1).toByteArray()))
            assertEquals(true, subscribedEvents.poll(5, TimeUnit.SECONDS))
            server!!.setScannerState(ScannerState.RUNNING)
            // 20 ads: one full batch of 16 right away, then 4 after the 100 ms delay.
            for (i in 0 until 20) server!!.publish(RawAdvertisement(0x100000L + i, -40 - i, 0, byteArrayOf(2, 1, 6)))
            val got = ArrayList<RawAdvertisement>()
            val sizes = ArrayList<Int>()
            while (got.size < 20) {
                val m = c.receive()
                when (m.type) {
                    MessageType.BLUETOOTH_LE_RAW_ADVERTISEMENTS_RESPONSE ->
                        RawAdvertisementsResponse.decode(m.payload).also { sizes += it.size; got += it }
                    MessageType.BLUETOOTH_SCANNER_STATE_RESPONSE -> {}
                    else -> error("unexpected ${m.type}")
                }
            }
            assertEquals(listOf(16, 4), sizes)
            assertEquals(-59, got.last().rssi)

            c.send(ApiMessage(MessageType.UNSUBSCRIBE_BLUETOOTH_LE_ADVERTISEMENTS_REQUEST))
            assertEquals(false, subscribedEvents.poll(5, TimeUnit.SECONDS))
            c.send(ApiMessage(MessageType.PING_REQUEST))
            c.receive(MessageType.PING_RESPONSE)
            c.send(ApiMessage(MessageType.DISCONNECT_REQUEST))
            c.receive(MessageType.DISCONNECT_RESPONSE)
        }
    }

    @Test
    fun plaintextEndToEnd() = runClient(null)

    @Test
    fun noiseEndToEnd() = runClient(ByteArray(32) { (it * 3).toByte() })

    @Test
    fun droppedSubscriberStopsScanning() {
        val port = startServer(null)
        Socket("127.0.0.1", port).use { socket ->
            val c = TestClient(socket, null)
            c.send(HelloRequest("test", 1, 12).encode())
            c.receive(MessageType.HELLO_RESPONSE)
            c.send(ApiMessage(MessageType.SUBSCRIBE_BLUETOOTH_LE_ADVERTISEMENTS_REQUEST, ProtoWriter().uint32(1, 1).toByteArray()))
            assertEquals(true, subscribedEvents.poll(5, TimeUnit.SECONDS))
        }
        // The socket closed without an unsubscribe: scanning must still stop.
        assertEquals(false, subscribedEvents.poll(5, TimeUnit.SECONDS))
        assertFalse(server!!.subscribed)
    }

    /**
     * The bug from 2026-12-12: HA pings only a device it hasn't heard from, so a proxy that keeps streaming
     * advertisements to a silent HA must ping it itself, and keep the connection while HA answers.
     */
    @Test
    fun busyProxyPingsSilentClientAndKeepsItWhileItAnswers() {
        val port = startPingServer()
        Socket("127.0.0.1", port).use { socket ->
            val c = hello(socket)
            c.send(ApiMessage(MessageType.SUBSCRIBE_BLUETOOTH_LE_ADVERTISEMENTS_REQUEST, ProtoWriter().uint32(1, 1).toByteArray()))
            assertEquals(true, subscribedEvents.poll(5, TimeUnit.SECONDS))
            val streaming = AtomicBoolean(true)
            val publisher = Thread {
                var i = 0L
                while (streaming.get()) {
                    server!!.publish(RawAdvertisement(0x100000L + i++, -50, 0, byteArrayOf(2, 1, 6)))
                    try { Thread.sleep(5) } catch (_: InterruptedException) { break }
                }
            }.apply { isDaemon = true; start() }
            try {
                // Three pings, each answered: each later ping proves the connection outlived the last
                // one's reply window (quiet + window). Ads kept flowing in between.
                var ads = 0
                var pings = 0
                while (pings < 3) {
                    val m = c.receive()
                    when (m.type) {
                        MessageType.BLUETOOTH_LE_RAW_ADVERTISEMENTS_RESPONSE -> ads++
                        MessageType.PING_REQUEST -> { pings++; c.send(ApiMessage(MessageType.PING_RESPONSE)) }
                    }
                }
                assertTrue("advertisements streamed meanwhile", ads >= 2)
                assertEquals(1, server!!.clientCount)
                assertTrue(clientCounts.isEmpty())
            } finally {
                streaming.set(false); publisher.join(2000)
            }
        }
        assertTrue(logs.none { "closing" in it })
    }

    /** A client that never answers is pinged once and closed after the reply window, with one log line. */
    @Test
    fun deadClientIsClosedWhenThePingGoesUnanswered() {
        val port = startPingServer()
        Socket("127.0.0.1", port).use { socket ->
            val c = hello(socket)
            val start = System.nanoTime()
            assertEquals(0, clientCounts.poll(5, TimeUnit.SECONDS))
            val tookMs = (System.nanoTime() - start) / 1_000_000
            assertTrue("closed after $tookMs ms", tookMs >= QUIET_MS + WINDOW_MS - 50)
            // What it was sent before the close: exactly one ping, then the end of the stream.
            c.receive(MessageType.PING_REQUEST)
            assertEndOfStream(c)
        }
        assertEquals(1, logs.count { "no answer to ping, closing" in it })
    }

    /** Anything the client sends, not just a PING_RESPONSE, restarts the quiet interval. */
    @Test
    fun inboundTrafficResetsTheQuietTimer() {
        val port = startPingServer()
        Socket("127.0.0.1", port).use { socket ->
            val c = hello(socket)
            // Talk for several quiet intervals, a message every quarter of one: no ping comes.
            val until = System.nanoTime() + QUIET_MS * 4 * 1_000_000L
            while (System.nanoTime() < until) {
                c.send(ApiMessage(MessageType.DEVICE_INFO_REQUEST))
                assertEquals(MessageType.DEVICE_INFO_RESPONSE, c.receive().type)
                Thread.sleep(QUIET_MS / 4L)
            }
            // Fall silent: now the ping comes. Answer it with other traffic, which counts too.
            c.receive(MessageType.PING_REQUEST)
            c.send(ApiMessage(MessageType.DEVICE_INFO_REQUEST))
            c.receive(MessageType.DEVICE_INFO_RESPONSE)
            // Still up past the window: the next quiet interval brings another ping, not a close.
            c.receive(MessageType.PING_REQUEST)
            assertEquals(1, server!!.clientCount)
        }
        assertTrue(logs.none { "closing" in it })
    }

    private fun assertEndOfStream(c: TestClient) {
        val m = try { c.receive() } catch (_: IOException) { return } // EOF or reset: closed
        error("expected the server to close, got message ${m.type}")
    }

    @Test
    fun wrongKeyIsRefused() {
        val port = startServer(ByteArray(32) { 1 })
        Socket("127.0.0.1", port).use { socket ->
            socket.soTimeout = 5000
            assertFalse(TestClient(socket, ByteArray(32) { 2 }).handshake())
        }
    }

    private companion object {
        const val QUIET_MS = 200
        const val WINDOW_MS = 300
    }
}
