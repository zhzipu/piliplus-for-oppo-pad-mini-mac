import Cocoa
import FlutterMacOS
import OpenGL.GL

class MainFlutterWindow: NSWindow {
  // Match media_kit_video's OpenGLHelpers. TextureHW force-unwraps the
  // pixel format and texture cache, and exits if context creation fails.
  private static func supportsVideoTexture() -> Bool {
    let attributes: [CGLPixelFormatAttribute] = [
      kCGLPFAOpenGLProfile, CGLPixelFormatAttribute(kCGLOGLPVersion_3_2_Core.rawValue),
      kCGLPFAAccelerated, kCGLPFADoubleBuffer,
      kCGLPFAColorSize, CGLPixelFormatAttribute(rawValue: 64),
      kCGLPFAColorFloat, kCGLPFABackingStore, kCGLPFAAllowOfflineRenderers,
      kCGLPFASupportsAutomaticGraphicsSwitching, CGLPixelFormatAttribute(rawValue: 0),
    ]
    var count: GLint = 0
    var format: CGLPixelFormatObj?
    guard CGLChoosePixelFormat(attributes, &format, &count) == kCGLNoError,
          let format else { return false }
    defer { CGLReleasePixelFormat(format) }
    var context: CGLContextObj?
    guard CGLCreateContext(format, nil, &context) == kCGLNoError,
          let context else { return false }
    defer { CGLReleaseContext(context) }
    var cache: CVOpenGLTextureCache?
    return CVOpenGLTextureCacheCreate(
      kCFAllocatorDefault, nil, context, format, nil, &cache
    ) == kCVReturnSuccess && cache != nil
  }

  private func applyOpaqueWindowAppearance() {
    // 恢复系统默认的不透明窗口背景
    self.isOpaque = true
    self.backgroundColor = .windowBackgroundColor

    // 正常显示标题栏时禁用透明效果
    if self.titleVisibility == .visible {
      self.titlebarAppearsTransparent = false
      self.styleMask.remove(.fullSizeContentView)
    }
  }

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController.init()
    // 先不显示窗口
    self.isReleasedWhenClosed = false
    self.contentViewController = flutterViewController
    self.setFrame(self.frame, display: true)

    applyOpaqueWindowAppearance()

    RegisterGeneratedPlugins(registry: flutterViewController)
    FlutterMethodChannel(
      name: "piliplus/video_output",
      binaryMessenger: flutterViewController.engine.binaryMessenger
    ).setMethodCallHandler { call, result in
      guard call.method == "supportsVideoTexture" else {
        result(FlutterMethodNotImplemented)
        return
      }
      result(MainFlutterWindow.supportsVideoTexture())
    }

    // 监听首帧渲染完成再显示窗口
    NotificationCenter.default.addObserver(
      forName: NSNotification.Name("io.flutter.embedding.engine.firstFrame"),
      object: flutterViewController.engine, queue: .main
    ) { [weak self] _ in
      guard let self else { return }
      // window_manager 配置完成后恢复不透明样式
      self.applyOpaqueWindowAppearance()
      self.makeKeyAndOrderFront(nil)
      NSApp.activate(ignoringOtherApps: true)
    }
    // 不在这里调用 makeKeyAndOrderFront
    super.awakeFromNib()
  }
}
