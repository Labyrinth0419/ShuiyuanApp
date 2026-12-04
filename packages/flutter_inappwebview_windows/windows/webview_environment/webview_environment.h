#ifndef FLUTTER_INAPPWEBVIEW_PLUGIN_WEBVIEW_ENVIRONMENT_H_
#define FLUTTER_INAPPWEBVIEW_PLUGIN_WEBVIEW_ENVIRONMENT_H_

#include <functional>
#include <memory>
#include <string>
#include <vector>
#include <WebView2.h>
#include <wil/com.h>

#include "../flutter_inappwebview_windows_plugin.h"
#include "webview_environment_channel_delegate.h"
#include "webview_environment_settings.h"

namespace flutter_inappwebview_plugin
{
  class WebViewEnvironment
  {
  public:
    static inline const wchar_t* CLASS_NAME = L"WebViewEnvironment";
    static inline const std::string METHOD_CHANNEL_NAME_PREFIX = "com.pichillilorenzo/flutter_webview_environment_";

    const FlutterInappwebviewWindowsPlugin* plugin;
    std::string id;

    std::unique_ptr<WebViewEnvironmentChannelDelegate> channelDelegate;

    WebViewEnvironment(const FlutterInappwebviewWindowsPlugin* plugin, const std::string& id);
    ~WebViewEnvironment();

    void create(const std::unique_ptr<WebViewEnvironmentSettings> settings, const std::function<void(HRESULT)> completionHandler);
    wil::com_ptr<ICoreWebView2Environment> getEnvironment()
    {
      return environment_;
    }
    // 非空 controller 的所有权交给调用方；复用时只借出 WebView，不关闭它。
    using CookieViewCallback = std::function<void(wil::com_ptr<ICoreWebView2Controller>, wil::com_ptr<ICoreWebView2>)>;
    void withCookieWebView(CookieViewCallback callback);
    bool isInterfaceSupported(const std::string& interfaceName) const;
    void getProcessInfos(const std::function<void(std::vector<std::shared_ptr<BrowserProcessInfo>>)> completionHandler) const;
    std::optional<std::string> getFailureReportFolderPath() const;

  private:
    void createHiddenController(CookieViewCallback callback) const;
    struct CookieHost;
    std::shared_ptr<CookieHost> cookieHost_;
    wil::com_ptr<ICoreWebView2Environment> environment_;
    EventRegistrationToken processInfosChangedToken_ = { 0 };
    EventRegistrationToken browserProcessExitedToken_ = { 0 };
    EventRegistrationToken newBrowserVersionAvailableToken_ = { 0 };
    WNDCLASS windowClass_ = {};
  };
}
#endif //FLUTTER_INAPPWEBVIEW_PLUGIN_WEBVIEW_ENVIRONMENT_H_