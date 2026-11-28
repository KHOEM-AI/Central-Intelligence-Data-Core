require_relative "boot"

require "rails"
require "action_controller/railtie"
require "action_view/railtie"

Bundler.require(*Rails.groups)

module __PASCAL__
  class Application < Rails::Application
    config.load_defaults 7.1
    config.eager_load = false
  end
end
