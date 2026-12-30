require "test_helper"
require "capybara/selenium/driver"
require_relative "test_helpers/chrome_reset"

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1000 ]
end
