package com.onyx.lwjgl2.uwp;

import java.util.ArrayDeque;
import java.util.Queue;

/** Small thread-safe event queue shared by the native CoreWindow callbacks. */
public final class InputQueue {
    public static final class Event {
        public final int type, code, x, y, wheel;
        public final char character;
        public final boolean down;
        Event(int type, int code, int x, int y, int wheel, char character, boolean down) {
            this.type = type; this.code = code; this.x = x; this.y = y;
            this.wheel = wheel; this.character = character; this.down = down;
        }
    }

    private static final Queue<Event> EVENTS = new ArrayDeque<Event>();
    private InputQueue() {}

    static synchronized void key(int key, char character, boolean down) {
        EVENTS.add(new Event(1, key, 0, 0, 0, character, down));
    }

    static synchronized void mouse(int x, int y, int button, boolean down, int wheel) {
        EVENTS.add(new Event(2, button, x, y, wheel, (char) 0, down));
    }

    public static synchronized Event poll() { return EVENTS.poll(); }
    public static synchronized void clear() { EVENTS.clear(); }
}
