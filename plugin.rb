# name: discourse-archiving
# about: Backup system for article topics
# version: 0.0.1
# authors: VIL

# frozen_string_literal: true

enabled_site_setting :archiving_enabled

#add_admin_route 'archive_processes.title', 'archive_processes'
after_initialize do
  require_relative "app/controllers/admin/archive_processes_controller"
  require_relative "lib/discourse_archive_manager"
  require_relative "lib/discourse_archiving/archive_uploader"
  require_relative "lib/discourse_archiving/pdf_generator"

  Discourse::Application.routes.append do
    post '/admin/archive_processes' => 'admin/archive_processes#create'
  end
end
