require 'minitest/autorun'
require_relative 'app'

class T < Minitest::Test
  def test_greet = assert_equal("Hello, A", greet("A"))
end
