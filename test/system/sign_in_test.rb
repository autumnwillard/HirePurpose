require "application_system_test_case"

class SignInTest < ApplicationSystemTestCase
  test "signing in and out" do
    visit root_path
    fill_in "Email", with: users(:one).email_address
    fill_in "Password", with: "password"
    click_on "Sign in"
    assert_text "Nothing is waiting on you."

    click_on "Sign out"
    assert_button "Sign in"
  end
end
