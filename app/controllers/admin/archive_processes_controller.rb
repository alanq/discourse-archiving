module Admin
  class ArchiveProcessesController < ::Admin::AdminController
    def create
      byebug
      DiscourseArchiveManager.call if SiteSetting.archiving_enabled
      render json: success_json
    end
  end
end
