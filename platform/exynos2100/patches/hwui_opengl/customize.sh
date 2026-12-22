# With debug.hwui.renderer unset, the stock Exynos 2100 libhwui picks OpenGL and the Android 17 donor one picks
# Vulkan. The r38 Mali driver then keeps showing the first frames of SBWC compressed video drawn inside an app
# (TextureView: WhatsApp statuses, TikTok) while the audio goes on. libhwui does not read ro.hwui.use_vulkan.
# The Vulkan toggle in Settings still overrides this value at boot.
SET_PROP "system" "debug.hwui.renderer" "skiagl"
