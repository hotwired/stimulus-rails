# frozen_string_literal: true

require "test_helper"
require "rails/generators"
require "tmpdir"

class InstallerTest < ActiveSupport::TestCase
  test "node installer with npm" do
    assert_install_command "package-lock.json", "npm install @hotwired/stimulus"
  end

  test "node installer with pnpm" do
    assert_install_command "pnpm-lock.yaml", "pnpm add @hotwired/stimulus"
  end

  test "node installer defaults to yarn" do
    assert_install_command nil, "yarn add @hotwired/stimulus"
  end

  private
    def assert_install_command(lockfile, expected)
      original_root = Rails.method(:root)

      Dir.mktmpdir do |directory|
        root = Pathname(directory)
        root.join(lockfile).write("") if lockfile
        generator = Rails::Generators::Base.new([], [], destination_root: directory)
        generator.source_paths << File.expand_path("../lib/install", __dir__)
        commands = []

        Rails.define_singleton_method(:root) { root }
        generator.define_singleton_method(:run) { |command| commands << command }

        capture_io { generator.apply("stimulus_with_node.rb") }
        assert_equal [expected], commands
      end
    ensure
      Rails.define_singleton_method(:root, original_root)
    end
end
