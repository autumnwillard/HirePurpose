require "test_helper"

class HomesControllerTest < ActionDispatch::IntegrationTest
  test "requires signing in" do
    get root_path
    assert_redirected_to new_session_path
  end

  test "shows home when signed in" do
    sign_in_as users(:one)
    get root_path
    assert_response :success
    assert_select ".logo[aria-label=HirePurpose] svg"
  end

  test "job counts include only candidates the person can see" do
    manager, reviewer = users(:one, :two)
    job = create_job(manager: manager, rounds: { "Screen" => [], "Final" => [ reviewer ] })
    2.times { |number| create_candidate(job, "Early #{number}") }
    create_candidate(job, "Late", round: "Final")

    sign_in_as manager
    get root_path
    assert_equal [ "2 Screen", "1 Final" ], css_select(".path li").map { |li| li.text.squish }

    sign_in_as reviewer
    get root_path
    assert_equal [ "1 Final" ], css_select(".path li").map { |li| li.text.squish }
  end
end
