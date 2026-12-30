require "test_helper"

class StatusTest < ActiveSupport::TestCase
  test "suggests a status from the weighted average" do
    {
      "1" => :hell_no, "1.94" => :hell_no,
      "1.95" => :not_a_fit, "2" => :not_a_fit, "2.94" => :not_a_fit,
      "2.95" => :on_the_fence, "3.64" => :on_the_fence,
      "3.65" => :strong_contender, "4.74" => :strong_contender,
      "4.75" => :hire_this_person, "5" => :hire_this_person
    }.each do |average, key|
      assert_equal key, Status.suggested_for(average.to_r).key, "for #{average}"
    end
  end
end
