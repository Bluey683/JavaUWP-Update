# Minecraft Alpha 1.2.6 — LWJGL 2 / Xbox CoreWindow adapter

This folder contains the first implementation layer for giving the legacy LWJGL 2 client a window backed by the Xbox application's existing UWP `CoreWindow`.

## Architecture

- `src/com/onyx/lwjgl2/uwp/CoreWindowBridge.java`: Java-to-native bridge for create, event pumping, presentation, resize queries, focus and shutdown.
- `src/com/onyx/lwjgl2/uwp/InputQueue.java`: thread-safe queue for keyboard and pointer events forwarded by the native host.
- `native/lwjgl2uwp_contract.h`: JNI export contract that the Xbox UWP C++ host must implement.
- `Build-AlphaJar.ps1`: overlays compiled, binary-compatible LWJGL 2 replacement classes into a separate copy of the client JAR.

The native host owns the actual CoreWindow and graphics context. The adapter must attach to that window; it must not create a desktop HWND or use AWT/Swing.

## Build the Java bridge

Use a Java 8 JDK (or newer compiler with Java 8 target):

```powershell
New-Item -ItemType Directory -Force .\out\bridge-classes | Out-Null
javac -source 8 -target 8 -d .\out\bridge-classes .\tools\alpha-jar-adapter\src\com\onyx\lwjgl2\uwp\*.java
```

This compiles the bridge contract only. It does **not** generate the required `org.lwjgl.opengl.Display`, `org.lwjgl.input.Keyboard`, or `org.lwjgl.input.Mouse` replacement classes.

## Package a fully adapted client

After implementing and compiling those three binary-compatible LWJGL 2 classes (plus the bridge classes) into the same adapter output directory:

```powershell
.\tools\alpha-jar-adapter\Build-AlphaJar.ps1 -InputJar .\minecraft-alpha-1.2.6.jar -AdapterClasses .\out\adapter-classes -OutputJar .\Alpha-1.2.6-CoreWindow.jar
```

The packager now refuses to emit an adapted JAR unless all three LWJGL 2 replacement classes exist and use Java 8 bytecode or older. It leaves the original JAR untouched and strips invalidated signature files from the output.

## Remaining work before it can launch

1. Inspect the exact Alpha 1.2.6 client JAR and derive every LWJGL 2 method/field descriptor it calls. The three replacement classes must be binary-compatible with those exact call sites.
2. Implement the Java `Display`, `Keyboard` and `Mouse` facades using `CoreWindowBridge` and the event queue.
3. Implement the JNI exports in the Xbox UWP C++ host, wiring them to the app's existing CoreWindow and graphics/presentation loop.
4. Map CoreWindow keyboard/pointer/controller events to LWJGL 2 semantics and implement timing, resize, focus and close behavior.
5. Compile/package and test on Xbox: boot to title screen, render, accept input, and shut down cleanly.

**Status:** bridge API and input queue added; JNI contract and stricter JAR packaging added. The LWJGL 2 replacement classes and native implementation are not yet complete, so this is not yet a launchable Alpha 1.2.6 port.
