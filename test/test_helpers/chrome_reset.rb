# Capybara 3.40 clears browser data between tests with origin "*", which newer
# Chrome versions reject. Clear all cookies and the app's own storage instead.
# Remove this once Capybara supports it.
module ChromeReset
  private
    def execute_cdp(cmd, params = {})
      return super unless cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"

      super("Network.clearBrowserCookies")
      if (server = Capybara.current_session.server)
        super(cmd, params.merge(origin: "http://#{server.host}:#{server.port}"))
      end
    end
end

Capybara::Selenium::Driver::ChromeDriver.prepend ChromeReset
