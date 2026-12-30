require "test_helper"

class FacesHelperTest < ActionView::TestCase
  test "every face is labeled with its status name" do
    FacesHelper::FACE_NAMES.each do |status, name|
      assert_includes face(status), %(aria-label="#{name}")
    end
  end

  test "only hire this person wears the crown" do
    crowned = FacesHelper::FACE_NAMES.keys.select { |status| face(status).include?("face__crown") }
    assert_equal [ :hire_this_person ], crowned
  end

  test "pending has no expression" do
    assert_not_includes face(:pending), "face__features"
  end
end
