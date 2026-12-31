require "test_helper"
require "capybara/selenium/driver"
require_relative "test_helpers/chrome_reset"

Capybara.enable_aria_label = true
Capybara.default_max_wait_time = 10 # A busy machine can take over 2 seconds to sign in.

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1000 ] do |options|
    # Google Chrome warns that "password" is a leaked password, and its warning blocks every click.
    options.add_preference("profile.password_manager_leak_detection", false)
  end
end
