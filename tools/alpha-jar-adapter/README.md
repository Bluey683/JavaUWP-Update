# Alpha 1.2.6 JAR Adapter Builder

This tool builds a **separate adapted client JAR** from a legally obtained Minecraft Alpha 1.2.6 client JAR. It never edits the input file.

## Goal

Replace the desktop LWJGL 2 window backend with a Java-side compatibility layer that forwards window lifecycle and input to the Xbox UWP host. The host must provide the matching JNI/native CoreWindow implementation; a JAR-only change cannot create a UWP CoreWindow or an OpenGL context.

## Build (Windows / PowerShell)

```powershell
.	ools\alpha-jar-adapter\Build-AlphaJar.ps1 -InputJar .\minecraft-alpha-1.2.6.jar -OutputJar .\Alpha-1.2.6-CoreWindow.jar
```

The builder validates the input archive, preserves all original entries, writes to a temporary archive, and outputs a distinct JAR. The adapter overlay is intentionally required as an explicit input until the CoreWindow JNI backend is implemented:

```powershell
.	ools\alpha-jar-adapter\Build-AlphaJar.ps1 -InputJar .\minecraft-alpha-1.2.6.jar -AdapterClasses .\out\adapter-classes -OutputJar .\Alpha-1.2.6-CoreWindow.jar
```

`AdapterClasses` must contain compiled, binary-compatible replacement LWJGL 2 classes and the UWP bridge classes. Do not use desktop LWJGL natives.

## Compatibility gates

- Java 8 bytecode/API compatibility.
- LWJGL 2 `Display`, `Keyboard`, and `Mouse` signatures used by Alpha 1.2.6 must be implemented.
- Native host exports the matching JNI methods and owns CoreWindow, graphics context, event pumping, and buffer swap.
- Verify title screen, resize, keyboard, pointer/controller input, rendering, and clean shutdown on Xbox.

**Status:** packaging builder scaffold. It does not claim a working CoreWindow adapter until the binary-compatible LWJGL 2 classes and UWP native backend are supplied and tested.
