class ArchiveProcessJob < ::Jobs::Base
  def execute(args)
    DiscourseArchiveManager.call
  end
end
