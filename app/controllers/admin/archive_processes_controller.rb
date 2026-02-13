plugins/discourse-archiving/app/controllers/admin/archive_processes_controller.rb
module Admin
  class ArchiveProcessesController < Admin::AdminController
    def create
      DiscourseArchiveManager.call if SiteSetting.archiving_enabled
      render json: success_json
    end
  end
end
