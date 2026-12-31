require "application_system_test_case"

class HiringTest < ApplicationSystemTestCase
  test "from a new job to a ranked candidate" do
    sign_in users(:one)
    click_on "New job"
    fill_in "Title", with: "Designer"

    # Adding resets weights to even. Removing does too, unless it was cleared first.
    assert_equal %w[ 34 33 33 ], weights
    click_on "Add metric"
    assert_equal %w[ 25 25 25 25 ], weights
    within(metric_rows.last) { click_on "Remove", match: :first }
    assert_equal %w[ 34 33 33 ], weights
    set_weights 70, 30, ""
    within(metric_rows.last) { click_on "Remove", match: :first }
    assert_equal %w[ 70 30 ], weights
    assert_text "Total: 100%"

    within metric_rows.first do
      click_on "Add an interview question"
      fill_in "Interview question", with: "Tell me about a project"
      check "Required"
    end
    click_on "Add round"
    all("[name='round_names[]']").last.set("Final")
    click_on "Create job"

    assert_text "Job created"
    fill_in "Email", with: users(:two).email_address
    click_on "Add"
    assert_text "Theo Two was added."

    click_on "Candidates"
    click_on "Add candidate"
    fill_in "Name", with: "Cam Candidate"
    attach_file "Resume", file_fixture("resume.txt")
    click_on "Add candidate"
    assert_text "Cam Candidate was added."
    click_on "Sign out"

    sign_in users(:two)
    click_on "Give feedback for Cam Candidate"
    rate "Skills", 5
    rate "Experience", 2
    assert_text "Use the suggestion: Strong contender"

    # Picking a face sticks it in the slot; going back to the suggestion clears it.
    find("input[type=radio][value='on_the_fence']", visible: :all).click
    assert_selector ".slot .face--on_the_fence"
    choose "Use the suggestion", exact: false, allow_label_click: true
    assert_text "Stick a face here"
    click_on "Submit feedback"
    assert_text "Add a note for “Tell me about a project”"
    fill_in "Tell me about a project (required)", with: "Clear and honest"
    click_on "Submit feedback"
    assert_text "Feedback submitted."
    click_on "Sign out"

    sign_in users(:one)
    click_on "Designer"
    find("[aria-label='Theo Two: Strong contender']").click
    within("dialog[open]") { assert_text "Clear and honest" and click_on "Close" }
    # Both pages have this button, so wait for each page before pressing it.
    click_on "Cam Candidate"
    assert_page "Cam Candidate"
    click_on "Move to Final: Cam Candidate"
    within("dialog[open]") { assert_text "Move Cam Candidate to Final?" and click_on "Cancel" }
    assert_no_selector "dialog[open]"
    assert_text "Designer, Screen"

    # The job page asks too, and comes back to the board.
    click_on "Designer"
    assert_page "Designer"
    click_on "Move to Final: Cam Candidate"
    click_on "Yes, move"
    assert_text "Cam Candidate moved to Final."
    wait_for_motion
    click_on "Cam Candidate"
    assert_page "Cam Candidate"
    click_on "Reject"
    click_on "Yes, reject"
    assert_text "Cam Candidate was moved to Rejected."
    click_on "Rejected (1)"
    assert_text "Back to active candidates" # The job page links to them too.
    click_on "Cam Candidate"
    assert_page "Cam Candidate"
    click_on "Restore"
    assert_text "Cam Candidate is back in Final."
  end

  private
    def sign_in(user)
      visit root_path
      fill_in "Email", with: user.email_address
      fill_in "Password", with: "password"
      click_on "Sign in"
      assert_text "Your jobs"
    end

    # Turbo can show a saved copy of a page first, and clicks on that copy get lost.
    def assert_page(heading)
      assert_selector "h1", text: heading
      assert_no_selector "html[data-turbo-preview]"
    end

    # A card that just moved hops into place, and a click can miss it in the air.
    def wait_for_motion
      page.evaluate_async_script <<~JS
        const done = arguments[0]
        Promise.allSettled(document.getAnimations().map(animation => animation.finished)).then(() => done())
      JS
    end

    def metric_rows = all(".metric-row")
    def weights = all("[data-weight]").map(&:value)
    def set_weights(*values) = all("[data-weight]").zip(values).each { |input, value| input.fill_in(with: value) }

    def rate(metric, value)
      find("fieldset", text: /\A#{metric}/).find("input[type=radio][value='#{value}']", visible: :all).click
    end
end
