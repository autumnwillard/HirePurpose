require "test_helper"
require "capybara/selenium/driver"
require_relative "test_helpers/chrome_reset"

Capybara.enable_aria_label = true
Capybara.default_max_wait_time = 10 # GitHub's machines can be slow

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1000 ]
end
