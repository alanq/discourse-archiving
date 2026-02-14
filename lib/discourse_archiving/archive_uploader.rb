module DiscourseArchiving
  class ArchiveUploader
    def self.to_archive_org(pdf_path, post)
      # Using Internet Archive's Ruby gem
      # gem 'internetarchive'
      
      prefix = SiteSetting.archiving_prefix.blank? ? '' :
                "#{SiteSetting.archiving_prefix}-"
      identifier = "#{prefix}#{post.id}-#{post.topic.slug}"
      
      # TODO set creator to post author name?
      metadata = {
        title: post.topic.title,
        creator: SiteSetting.title,
        description: "Archived from #{Discourse.base_url}",
        date: post.created_at.strftime('%Y-%m-%d'),
        collection: 'opensource',
        original_url: "#{Discourse.base_url}/t/#{post.topic.slug}/#{post.topic.id}"
      }
      
      # In production, you'd use:
      # require 'internetarchive'
      # item = InternetArchive::Item.new(identifier)
      # item.upload(pdf_path, metadata: metadata)
      # return "https://archive.org/details/#{identifier}"
      
      # For now, mock response
      "https://archive.org/details/#{identifier}"
    end
    
    def self.to_git(pdf_path, post)
      # Push to GitLab/GitHub via API
      repo_url = SiteSetting.archiving_git_repo_url
      return unless repo_url
      
      filename = "posts/#{post.id}-#{post.topic.slug}.pdf"
      
      # Using git via system calls
      Dir.mktmpdir do |dir|
        repo_dir = "#{dir}/repo"
        
        # Clone repo
        `git clone #{repo_url} #{repo_dir}`
        
        # Copy file
        FileUtils.cp(pdf_path, "#{repo_dir}/#{filename}")
        
        # Commit and push
        Dir.chdir(repo_dir) do
          `git add #{filename}`
          `git commit -m "Archive post #{post.id}: #{post.topic.title}"`
          `git push`
        end
      end
      
      # Return raw file URL (GitLab/GitHub)
      "#{repo_url.gsub('.git', '')}/raw/main/#{filename}"
    end
  end
end
