# frozen_string_literal: true

require "test_helper"

class RecordingStudioLogsTest < Minitest::Test
  def test_version_matches_release
    assert_equal "0.10.0", ::RecordingStudioLogs::VERSION
  end

  def test_engine_exists
    assert_kind_of Class, ::RecordingStudioLogs::Engine
  end

  def test_upgrade_notes_require_recording_studio_7_7_migrations
    notes = File.read(File.expand_path("../UPGRADING.md", __dir__))
    section = notes.split(/^# Upgrade to 0.8.0/, 2).first

    required = "Hosts moving to Recording Studio 7.7 must run the Recording Studio 7.4, 7.5, and 7.7 migrations."
    must_run = "Hosts MUST run the Recording Studio 7.4, 7.5 and 7.7 migrations if they have not."
    flat_pack_note = "flat_pack 0.2.0 is supported; hosts moving to 0.2 must remove the manual " \
                     "`flat_pack/heroicons` importmap pin and any `flat-pack--icon` controller registration."

    assert_includes section, required
    assert_includes section, must_run
    assert_includes section, flat_pack_note
    assert_includes section, "The dummy does not copy those migrations."
    assert_includes section, "Logs does not ship them."
    refute_includes section, "optional index"
  end

  def test_gemspec_requires_recording_studio_7
    gemspec = File.read(File.expand_path("../recording_studio_logs.gemspec", __dir__))

    assert_includes gemspec, 'spec.add_dependency "recording_studio", ">= 7.0", "< 8.0"'
    assert_includes gemspec, 'spec.add_dependency "recording_studio_metrics", ">= 0.9.0", "< 1.0"'
  end

  def test_gemspec_excludes_cursor_config
    spec = Gem::Specification.load(File.expand_path("../recording_studio_logs.gemspec", __dir__))
    cursor_files = spec.files.select { |path| path == ".cursor" || path.split("/").include?(".cursor") }

    assert_empty cursor_files, "gemspec must not package .cursor/ (got #{cursor_files.inspect})"
  end

  def test_cursor_environment_is_repo_managed_without_snapshot
    path = File.expand_path("../.cursor/environment.json", __dir__)
    json = JSON.parse(File.read(path))

    assert_equal "recording-studio-logs", json["name"]
    assert_equal ".cursor/install.sh", json["install"]
    assert_equal ".cursor/start.sh", json["start"]
    refute json.key?("snapshot"), "snapshot pins a Personal build and skips install"
    refute json.key?("agentCanUpdateSnapshot")
  end

  def test_cursor_install_still_fetches_skills
    install_script = File.read(File.expand_path("../.cursor/install.sh", __dir__))

    assert_includes install_script, "fetch-skills.sh"
  end

  def test_root_gemfile_pins_github_tags_and_leaves_admin
    gemfile = File.read(File.expand_path("../Gemfile", __dir__))

    assert_includes gemfile, 'gem "recording_studio", "~> 7.17", github: "bowerbird-app/RecordingStudio", ' \
                             'tag: "v7.17.0"'
    refute_includes gemfile, 'tag: "v7.8.0"'
    refute_includes gemfile, 'tag: "v7.7.1"'
    refute_includes gemfile, 'tag: "v7.4.0"'
    assert_includes gemfile, 'gem "flat_pack", "~> 0.5", github: "bowerbird-app/flatpack", tag: "v0.5.42"'
    refute_includes gemfile, 'tag: "v0.2.0"'
    refute_includes gemfile, 'tag: "v0.1.378"'
    refute_includes gemfile, 'tag: "v0.1.377"'
    assert_includes gemfile, 'gem "recording_studio_accessible", "~> 0.71"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_accessible", tag: "v0.71.0", require: false'
    refute_includes gemfile, 'tag: "v0.56.0"'
    refute_includes gemfile, 'tag: "v0.54.1"'
    refute_includes gemfile, 'tag: "v0.46.0"'
    assert_includes gemfile, 'gem "recording_studio_metrics", "~> 0.12"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_metrics", tag: "v0.12.0", require: false'
    refute_includes gemfile, 'tag: "v0.10.0"'
    refute_includes gemfile, 'tag: "v0.9.2"'
    refute_includes gemfile, 'tag: "v0.9.1"'
    assert_includes gemfile, 'gem "recording_studio_admin", "~> 2.34"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_admin", tag: "v2.34.1", require: false'
    refute_includes gemfile, 'tag: "v2.19.1"'
    refute_includes gemfile, 'tag: "v2.19.0"'
    refute_includes gemfile, 'tag: "v2.18.0"'
    assert_includes gemfile, 'gem "recording_studio_orderable", "~> 0.12"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_orderable", tag: "v0.12.4", require: false'
    assert_includes gemfile, 'gem "recording_studio_trashable", "~> 1.3"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_trashable", tag: "v1.3.4", require: false'
    refute_includes gemfile, 'tag: "v1.2.3"'
    refute_includes gemfile, 'tag: "v1.2.1"'
    refute_includes gemfile, 'tag: "v1.0.1"'
  end

  def test_dummy_gemfile_pins_core_7_github_tags
    gemfile = File.read(File.expand_path("dummy/Gemfile", __dir__))

    assert_includes gemfile, 'gem "recording_studio", "~> 7.17", github: "bowerbird-app/RecordingStudio", ' \
                             'tag: "v7.17.0"'
    refute_includes gemfile, 'tag: "v7.8.0"'
    refute_includes gemfile, 'tag: "v7.7.1"'
    refute_includes gemfile, 'tag: "v7.4.0"'
    refute_includes gemfile, 'tag: "v7.3.0"'
    refute_includes gemfile, 'tag: "v4.7.0"'
    refute_includes gemfile, 'tag: "v4.5.0"'
    assert_includes gemfile, 'gem "recording_studio_accessible", "~> 0.71"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_accessible", tag: "v0.71.0"'
    refute_includes gemfile, 'tag: "v0.56.0"'
    refute_includes gemfile, 'tag: "v0.54.1"'
    refute_includes gemfile, 'tag: "v0.46.0"'
    refute_includes gemfile, 'tag: "v0.45.1"'
    assert_includes gemfile, 'gem "recording_studio_trashable", "~> 1.3"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_trashable", tag: "v1.3.4", require: false'
    refute_includes gemfile, 'tag: "v1.2.3"'
    refute_includes gemfile, 'tag: "v1.2.1"'
    refute_includes gemfile, 'tag: "v1.0.1"'
    refute_includes gemfile, 'tag: "v1.0.0"'
    refute_includes gemfile, 'tag: "v0.18.0"'
    refute_includes gemfile, 'tag: "v0.17.0"'
    refute_includes gemfile, 'tag: "v0.10.1"'
    assert_includes gemfile, 'gem "recording_studio_root_switchable", "~> 0.22"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_root_switchable", tag: "v0.22.1"'
    refute_includes gemfile, 'tag: "v0.16.1"'
    refute_includes gemfile, 'tag: "v0.16.0"'
    assert_includes gemfile, 'gem "recording_studio_cache", "~> 0.11"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_cache", tag: "v0.11.0"'
    refute_includes gemfile, 'tag: "v0.8.0"'
    refute_includes gemfile, 'tag: "v0.7.1"'
    refute_includes gemfile, 'tag: "v0.7.0"'
    assert_includes gemfile, 'gem "recording_studio_metrics", "~> 0.12"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_metrics", tag: "v0.12.0"'
    refute_includes gemfile, 'tag: "v0.10.0"'
    refute_includes gemfile, 'tag: "v0.9.2"'
    refute_includes gemfile, 'tag: "v0.9.1"'
    refute_includes gemfile, 'tag: "v0.9.0"'
    refute_includes gemfile, 'RecordingStudio_accessible", tag: "v0.6.0"'
    refute_includes gemfile, 'tag: "v0.5.1"'
    refute_includes gemfile, 'tag: "v0.5.0"'
    assert_includes gemfile, 'gem "flat_pack", "~> 0.5", github: "bowerbird-app/flatpack", tag: "v0.5.42"'
    refute_includes gemfile, 'tag: "v0.2.0"'
    refute_includes gemfile, 'tag: "v0.1.378"'
    refute_includes gemfile, 'tag: "v0.1.377"'
    refute_includes gemfile, "recording_studio/v3.0.0"
    refute_includes gemfile, 'tag: "v4.4.0"'
    refute_includes gemfile, 'tag: "v4.3.0"'
    refute_includes gemfile, 'tag: "v4.2.2"'
    refute_includes gemfile, 'tag: "v4.2.1"'
    refute_includes gemfile, 'tag: "v4.2.0"'
    refute_includes gemfile, 'tag: "v0.7.2"'
    refute_includes gemfile, 'tag: "v0.1.196"'
    refute_includes gemfile, 'tag: "v0.1.177"'
    refute_includes gemfile, 'tag: "v0.1.133"'
    refute_includes gemfile, 'tag: "0.3.1"'
  end

  def test_dummy_schema_includes_accessible_depends_on_recording_id
    schema = File.read(File.expand_path("dummy/db/schema.rb", __dir__))
    migration = File.read(
      File.expand_path(
        "dummy/db/migrate/20260911024811_add_depends_on_recording_id_to_recording_studio_accesses.rb",
        __dir__
      )
    )

    assert_includes schema, 't.uuid "depends_on_recording_id"'
    assert_includes schema, "index_recording_studio_accesses_on_depends_on_recording_id"
    assert_includes migration, "add_column :recording_studio_accesses, :depends_on_recording_id, :uuid"
    assert_includes schema, 'create_table "recording_studio_access_invitations"'
    assert_includes schema, "idx_rs_access_invitations_token_digest"
    invitation_migration = File.read(
      File.expand_path(
        "dummy/db/migrate/20261001000011_create_recording_studio_access_invitations.rb",
        __dir__
      )
    )
    assert_includes invitation_migration, "create_table :recording_studio_access_invitations"
    assert_includes schema, 't.string "role", default: "view", null: false'
    refute_includes schema, 't.integer "role", default: 0, null: false'
    role_migration = Dir.glob(
      File.expand_path("dummy/db/migrate/*_change_recording_studio_accesses_role_to_string.rb", __dir__)
    ).max
    assert role_migration, "expected role-column migration in dummy db/migrate"
    assert_includes File.read(role_migration), "change_column :recording_studio_accesses, :role, :string"

    assert_includes schema, 'create_table "recording_studio_access_constraints"'
    assert_includes schema, 'create_table "recording_studio_access_rules"'
    assert_includes schema, "index_recording_studio_access_constraints_on_action"
    assert_includes schema, "index_recording_studio_access_rules_on_action"
    constraint_migration = Dir.glob(
      File.expand_path("dummy/db/migrate/*_create_recording_studio_access_constraints.rb", __dir__)
    ).max
    rule_migration = Dir.glob(
      File.expand_path("dummy/db/migrate/*_create_recording_studio_access_rules.rb", __dir__)
    ).max
    assert constraint_migration, "expected access constraints migration in dummy db/migrate"
    assert rule_migration, "expected access rules migration in dummy db/migrate"
    assert_includes File.read(constraint_migration), "create_table :recording_studio_access_constraints"
    assert_includes File.read(rule_migration), "create_table :recording_studio_access_rules"

    events_table = schema[/create_table "recording_studio_events".*?^  end/m]
    assert_includes events_table, 't.uuid "root_recording_id", null: false'
    events_migration = File.read(
      File.expand_path(
        "dummy/db/migrate/20261114090000_add_root_recording_id_to_recording_studio_events.rb",
        __dir__
      )
    )
    assert_includes events_migration, "add_column :recording_studio_events, :root_recording_id, :uuid"
    assert_includes schema, "index_rs_events_on_root_and_timeline"
    assert_includes schema, "index_rs_events_on_impersonator_and_occurred_at"
  end

  def test_template_does_not_ship_copied_core_hooks_or_base_service
    refute File.exist?(File.expand_path("../lib/recording_studio_logs/hooks.rb", __dir__))
    refute File.exist?(File.expand_path("../lib/recording_studio_logs/services/base_service.rb", __dir__))
    refute File.exist?(File.expand_path("../lib/recording_studio_logs/services/example_service.rb", __dir__))
  end

  def test_logs_gem_does_not_register_an_example_capability
    refute File.exist?(File.expand_path("../lib/recording_studio_logs/capabilities/example.rb", __dir__))
    refute RecordingStudio.capability_enabled?(:example, for: "Workspace")
  end

  def test_dummy_app_uses_recording_studio_default_layout
    application_controller_path = File.expand_path("dummy/app/controllers/application_controller.rb", __dir__)
    controller_source = File.read(application_controller_path)

    assert_includes controller_source, "include RecordingStudio::ControllerLayout"
    assert_includes controller_source, "recording_studio_layout"
    assert_includes controller_source, "RecordingStudio::DEFAULT_LAYOUT"
    assert_includes controller_source, "devise_controller? ? \"application\""
    refute_includes controller_source, "flat_pack_sidebar"
    refute File.exist?(File.expand_path("dummy/app/views/layouts/flat_pack_sidebar.html.erb", __dir__))
    refute File.exist?(File.expand_path("dummy/app/views/layouts/flat_pack/_sidebar.html.erb", __dir__))
  end

  def test_dummy_login_layout_keeps_flatpack_assets_without_tight_main_offset
    application_layout = File.read(File.expand_path("dummy/app/views/layouts/application.html.erb", __dir__))

    assert_includes application_layout, '<html data-theme="rounded">'
    assert_includes application_layout, 'stylesheet_link_tag "flat_pack/variables"'
    assert_includes application_layout, 'stylesheet_link_tag "flat_pack/application"'
    assert_includes application_layout, 'stylesheet_link_tag "flat_pack/rich_text"'
    assert_includes application_layout, "javascript_importmap_tags"
    assert_includes application_layout, "min-h-screen"
    refute_includes application_layout, "mt-28"
    refute_includes application_layout, "flat_pack_sidebar"
  end

  def test_dummy_tailwind_keeps_flatpack_theme_selection_in_flatpack
    tailwind_source = File.read(File.expand_path("dummy/app/assets/tailwind/application.css", __dir__))

    assert_includes tailwind_source, "../../../vendor/engines/flat_pack/app/components"
    assert_includes tailwind_source, "../../../vendor/engines/recording_studio/app/views"
    refute_includes tailwind_source, "vendor/bundle/**/flatpack/app/components"
    refute_includes tailwind_source, "recordingstudio-*"
    refute_includes tailwind_source, "@theme"
    refute_includes tailwind_source, ":root {"
    refute_includes tailwind_source, "--color-fp-primary"

    head_partial = File.read(
      File.expand_path("dummy/app/views/recording_studio/_default_layout_head.html.erb", __dir__)
    )
    assert_includes head_partial, 'stylesheet_link_tag "flat_pack/application"'

    rake_task = File.read(File.expand_path("dummy/lib/tasks/tailwindcss.rake", __dir__))
    assert_includes rake_task, "FlatPack::Engine.root"
    assert_includes rake_task, "RecordingStudio::Engine.root"
    assert_includes rake_task, "tailwindcss:link_engine_sources"
    assert_includes tailwind_source, '@source "../../../vendor/engines/flat_pack/app/components"'
  end

  def test_dummy_drops_flat_pack_heroicons_pin_and_icon_controller
    importmap = File.read(File.expand_path("dummy/config/importmap.rb", __dir__))
    install_page = File.read(File.expand_path("dummy/install_page.html", __dir__))

    refute_includes importmap, "flat_pack/heroicons"
    refute_includes importmap, "flat-pack--icon"
    refute_includes install_page, "flat_pack/heroicons"
    refute_includes install_page, "icon_controller"
    refute_includes install_page, "flat-pack--icon"
  end

  def test_recording_studio_keeps_strict_recordable_declarations_enabled
    initializer_path = File.expand_path("dummy/config/initializers/recording_studio.rb", __dir__)
    initializer_source = File.read(initializer_path)

    assert_includes initializer_source, "config.require_recordable_declarations = true"
    assert_includes initializer_source, "config.recordable_types = [ \"Workspace\", \"Folder\", \"Page\" ]"
    assert_includes initializer_source, "config.authorize_write"
    assert_includes initializer_source, "actor == Current.actor"
    refute_includes initializer_source, "allow_unauthorized_writes"
    refute_includes initializer_source, "config.include_children"
    refute_includes initializer_source, "config.features."
    refute_includes initializer_source, "v3"
  end

  def test_dummy_readme_explains_dummy_app_purpose
    readme_path = File.expand_path("dummy/README.md", __dir__)
    readme_source = File.read(readme_path)

    assert_includes readme_source, "This Rails app exists to validate RecordingStudioLogs"
    assert_includes readme_source, "/recording_studio"
    assert_includes readme_source, "redirects to `/`"
    refute_includes readme_source, "flat_pack_sidebar"
  end

  def test_product_readme_is_the_template_guide
    readme = File.read(File.expand_path("../README.md", __dir__))

    assert_includes readme, "RecordingStudio"
    assert_includes readme, "dummy GitHub tag `v7.17.0`"
    refute_includes readme, "dummy GitHub tag `v7.8.0`"
    refute_includes readme, "dummy GitHub tag `v7.7.1`"
    refute_includes readme, "dummy GitHub tag `v7.4.0`"
    refute_includes readme, "dummy GitHub tag `v7.3.0`"
    refute_includes readme, "dummy GitHub tag `v4.7.0`"
    refute_includes readme, "dummy GitHub tag `v4.5.0`"
    assert_includes readme, "dummy GitHub tag `v0.5.42`"
    refute_includes readme, "dummy GitHub tag `v0.2.0`"
    refute_includes readme, "dummy GitHub tag `v0.1.378`"
    refute_includes readme, "dummy GitHub tag `v0.1.377`"
    assert_includes readme, "dummy GitHub tag `v0.71.0`"
    refute_includes readme, "dummy GitHub tag `v0.56.0`"
    refute_includes readme, "dummy GitHub tag `v0.54.1`"
    refute_includes readme, "dummy GitHub tag `v0.46.0`"
    refute_includes readme, "dummy GitHub tag `v0.45.1`"
    assert_includes readme, "dummy GitHub tag `v1.3.4` for Trashable"
    refute_includes readme, "dummy GitHub tag `v1.2.3`"
    refute_includes readme, "dummy GitHub tag `v1.2.1`"
    refute_includes readme, "dummy GitHub tag `v1.0.1`"
    refute_includes readme, "dummy GitHub tag `v1.0.0`"
    refute_includes readme, "dummy GitHub tag `v0.18.0`"
    refute_includes readme, "dummy GitHub tag `v0.17.0`"
    refute_includes readme, "dummy GitHub tag `v0.10.1`"
    assert_includes readme, "dummy GitHub tag `v0.22.1` for Root Switchable"
    refute_includes readme, "dummy GitHub tag `v0.16.1`"
    refute_includes readme, "dummy GitHub tag `v0.16.0`"
    assert_includes readme, "dummy GitHub tag `v0.12.0` for Metrics"
    refute_includes readme, "dummy GitHub tag `v0.10.0`"
    refute_includes readme, "dummy GitHub tag `v0.9.2`"
    refute_includes readme, "dummy GitHub tag `v0.9.1`"
    refute_includes readme, "dummy GitHub tag `v0.9.0`"
    assert_includes readme, "dummy GitHub tag `v0.11.0` for Cache"
    refute_includes readme, "dummy GitHub tag `v0.8.0`"
    refute_includes readme, "dummy GitHub tag `v0.7.1`"
    refute_includes readme, "dummy GitHub tag `v0.7.0`"
    refute_includes readme, "dummy GitHub tag `v0.7.2`"
    refute_includes readme, "dummy GitHub tag `v0.5.1`"
    refute_includes readme, "dummy GitHub tag `v4.4.0`"
    refute_includes readme, "dummy GitHub tag `v4.3.0`"
    refute_includes readme, "dummy GitHub tag `v4.2.2`"
    refute_includes readme, "dummy GitHub tag `v4.2.1`"
    refute_includes readme, "dummy GitHub tag `v4.2.0`"
    refute_includes readme, "v0.1.177"
    assert_equal "0.10.0", ::RecordingStudioLogs::VERSION
    refute_includes readme, "v0.1.133"
    refute_includes readme, "v3 declarations"
    refute_includes readme, "RecordingStudio v3"
    refute_includes readme, "ExampleService"
    refute_includes readme, "recording_studio/v3.0.0"
  end

  def test_dummy_home_page_lists_logs
    view_path = File.expand_path("dummy/app/views/home/index.html.erb", __dir__)
    view_source = File.read(view_path)

    assert_includes view_source, 'title: "What\'s counting"'
    assert_includes view_source, "Site views and downloads this dummy rolls up."
    assert_includes view_source, "FlatPack::Table::Component"
    assert_includes view_source, "dummy_page_nav"
    refute_includes view_source, "Template Demo"
    refute_includes view_source, "FlatPack::Breadcrumb::Component"
  end

  def test_dummy_docs_pages_use_minimal_flatpack_documentation_components
    docs_view_paths = Dir[File.expand_path("dummy/app/views/docs/*.html.erb", __dir__)].reject do |view_path|
      File.basename(view_path).start_with?("_")
    end
    refute_empty docs_view_paths

    docs_view_paths.each do |view_path|
      view_source = File.read(view_path)

      assert_includes view_source, "dummy_page_nav"
      assert_includes view_source, "FlatPack::PageTitle::Component"
      refute_includes view_source, "FlatPack::Card::Component"
      refute_includes view_source, "FlatPack::Breadcrumb::Component"
    end

    methods_view = File.read(File.expand_path("dummy/app/views/docs/methods.html.erb", __dir__))
    assert_includes methods_view, "FlatPack::SectionTitle::Component"
    assert_includes methods_view, "FlatPack::CodeBlock::Component"

    gem_views_view = File.read(File.expand_path("dummy/app/views/docs/gem_views.html.erb", __dir__))
    assert_includes gem_views_view, "FlatPack::Table::Component"
    refute_includes gem_views_view, "FlatPack::List::Component"

    recordable_types_view = File.read(File.expand_path("dummy/app/views/docs/recordable_types.html.erb", __dir__))
    assert_includes recordable_types_view, "FlatPack::List::Component"
    refute_includes recordable_types_view, "v3 parent/root"

    recordings_tree_view = File.read(File.expand_path("dummy/app/views/docs/recordings_tree.html.erb", __dir__))
    assert_includes recordings_tree_view, "FlatPack::Tree::Component"
    refute_includes recordings_tree_view, "Current structure"
    refute_includes recordings_tree_view, "This tree is generated from RecordingStudio::Recording records"
  end

  def test_dummy_recordings_tree_view_omits_structure_section_copy
    recordings_tree_view = File.read(File.expand_path("dummy/app/views/docs/recordings_tree.html.erb", __dir__))

    assert_includes recordings_tree_view, 'title: "Recordings tree"'
    assert_includes recordings_tree_view, "FlatPack::Tree::Component"
    recording_tree_partial = File.read(File.expand_path("dummy/app/views/docs/_recording_tree_node.html.erb", __dir__))
    assert_includes recording_tree_partial, "parent_builder.node"
    refute_includes recordings_tree_view, "Current structure"
    refute_includes recordings_tree_view, "This tree is generated from RecordingStudio::Recording records"
  end

  def test_engine_does_not_ship_a_home_view
    view_path = File.expand_path("../app/views/recording_studio_logs/home/index.html.erb", __dir__)

    refute File.exist?(view_path)
  end

  def test_engine_does_not_ship_application_controller
    controller_path = File.expand_path("../app/controllers/recording_studio_logs/application_controller.rb", __dir__)

    refute File.exist?(controller_path)
    refute defined?(RecordingStudioLogs::ApplicationController)
  end

  def test_lockfiles_meet_audit_floors
    root_lock = File.read(File.expand_path("../Gemfile.lock", __dir__))
    dummy_lock = File.read(File.expand_path("dummy/Gemfile.lock", __dir__))

    crass = lambda do |lock|
      match = lock.match(/^    crass \(([0-9.]+)\)/)
      Gem::Version.new(match[1])
    end
    net_ssh = dummy_lock.match(/^    net-ssh \(([0-9.]+)\)/)

    assert crass.call(root_lock) >= Gem::Version.new("1.0.8")
    assert crass.call(dummy_lock) >= Gem::Version.new("1.0.8")
    assert Gem::Version.new(net_ssh[1]) >= Gem::Version.new("7.3.5")
  end
end
