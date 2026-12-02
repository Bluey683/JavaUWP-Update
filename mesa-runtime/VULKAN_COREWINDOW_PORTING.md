# Vulkan presentation on Xbox UWP (CoreWindow)

## Status

**Not implemented.** The launcher currently supports its OpenGL/WGL path. Packaging
`vulkan-1.dll`, Mesa Dozen (`vulkan_dzn.dll`) and its ICD manifest only makes
Vulkan device discovery potentially available; it does not provide a presentable
surface for Minecraft.

Minecraft 26.2, 26.3 and 26.4 use the same UWP GLFW shim, so this limitation
applies to all three versions.

## Required architecture

A real implementation must provide all of the following as one tested change:

1. A UWP-capable Vulkan WSI implementation in the Mesa Vulkan driver/loader
   stack. The implementation must accept the app's `ICoreWindow` and create a
   swapchain whose images can be presented to that window.
2. A supported bridge to the Xbox graphics stack. A possible native presentation
   primitive is a DXGI swapchain created for `CoreWindow`; this alone is not a
   Vulkan surface and must be integrated with the Dozen ICD's WSI and image
   ownership/synchronization.
3. GLFW exports that advertise only the actual extension(s) implemented by
   that WSI, create the corresponding surface, and report presentation support
   for the selected queue family.
4. Packaging of every required loader, ICD, WSI component and manifest in the
   UWP package, with architecture and dependency validation.
5. Runtime tests on Xbox Dev Mode: enumerate the physical device, enumerate
   surface formats and present modes, create a swapchain, acquire/render/present
   repeatedly, resize/close safely, and verify no device loss.

## Important constraints

- `ICoreWindow` is a WinRT object, not an `HWND`. Do not pass it to
  `vkCreateWin32SurfaceKHR` or pretend it is a Win32 window.
- Do not advertise `VK_KHR_win32_surface`, `glfwVulkanSupported()`, or
  presentation support until the complete surface and present path exists.
- `IDXGIFactory2::CreateSwapChainForCoreWindow` creates a DXGI swapchain; it
  does not automatically make that swapchain a Vulkan `VkSurfaceKHR`.
- A headless Vulkan surface, if available, is not a substitute for displaying
  Minecraft frames on the Xbox.
- Keep OpenGL/WGL as the supported fallback until the end-to-end Xbox tests pass.

## Current GLFW shim behavior

The shim forwards `glfwGetInstanceProcAddress` to the Vulkan loader when the
loader hook is supplied, but reports Vulkan presentation as unavailable and
returns `VK_ERROR_EXTENSION_NOT_PRESENT` from surface creation. This is
intentional fail-closed behavior, not a missing export to work around.

## Completion criteria

Do not mark Vulkan as supported for 26.2/26.3/26.4 until all five runtime tests
above pass on the target Xbox hardware and the launcher can select Vulkan
without breaking the OpenGL fallback.
