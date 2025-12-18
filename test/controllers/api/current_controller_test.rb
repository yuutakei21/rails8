require "test_helper"

class Api::CurrentControllerTest < ActionDispatch::IntegrationTest
  test "should get show" do
    get api_current_show_url
    assert_response :success
  end
end
