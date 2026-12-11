# frozen_string_literal: true

require "decidim/dev"

ENV["ENGINE_ROOT"] = File.dirname(__dir__)

Decidim::Dev.dummy_app_path = File.expand_path(File.join(__dir__, "decidim_dummy_app"))

class AntivirusValidator < ActiveModel::EachValidator
  def self.fake_virus
    @fake_virus ||= false
  end

  class << self
    attr_writer :fake_virus
  end

  def validate_each(record, attribute, _value)
    record.errors.add(attribute, :virus) if AntivirusValidator.fake_virus
  end
end

require "decidim/dev/test/base_spec_helper"

# Chrome 158 rejects Capybara's Storage.clearDataForOrigin call with origin "*".
# Use the base Selenium reset, which clears cookies and storage for the current origin.
# Remove once the fix is released (decidim/decidim#18202 or teamcapybara/capybara#2868).
Capybara::Selenium::Driver::ChromeDriver.class_eval do
  def reset!
    return unless @browser

    switch_to_window(window_handles.first)
    window_handles.slice(1..).each { |win| close_window(win) }
    super
  end
end
