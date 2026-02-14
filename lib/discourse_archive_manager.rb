class DiscourseArchiveManager
  # Triggered from a Job or Controller action
  def self.call
    # TODO add setting to categories
    category_name = Rails.env.production? ? 'The Articles' : 'General'
    archive_category(category_name)
  end

  def self.archive_category(category_name)
    category = Category.find_by(name: category_name)
    return unless category
    
    # Get recent posts from category
    topics = Topic
      .where(category_id: category.id)
      .where('created_at > ?', 7.days.ago) # Last week
      .where(archived: false)
    
    topics.each do |topic|
      first_post = topic.first_post
      byebug
      next unless first_post
      next if first_post.custom_fields['archived_at'] # Skip already archived
      
      archive_post(first_post)
    end
  end
  
  def self.archive_post(post)
    begin
      # 1. Generate PDF
      filename = "#{post.topic.slug}-#{post.id}.pdf"
      pdf_path = DiscourseArchiving::PdfGenerator.generate(post, filename)
      
      # 2. Upload to services based on rules
      archive_urls = {}
      
      if should_archive_to_public?(post)
        archive_urls[:archive_org] = DiscourseArchiving::ArchiveUploader.to_archive_org(pdf_path, post)
      end
      
      if should_archive_to_git?(post)
        archive_urls[:git] = DiscourseArchiving::ArchiveUploader.to_git(pdf_path, post)
      end
      
      # 3. Store URLs in post custom fields
      post.custom_fields['archive_urls'] = archive_urls
      post.custom_fields['archived_at'] = Time.now.iso8601
      post.save_custom_fields
      
      # 4. Add visible link to post (optional)
      # if SiteSetting.archive_system_add_links_to_posts
      #   add_archive_link_to_post(post, archive_urls)
      # end
      
      # 5. Log success
      Rails.logger.info "[ArchiveSystem] Archived post #{post.id}: #{archive_urls}"
      
    rescue => e
      Rails.logger.error "[ArchiveSystem] Failed to archive post #{post.id}: #{e.message}"
      raise e unless Rails.env.production?
    end
  end
  
  private
  
  def self.should_archive_to_public?(post)
    # Rule 1: Check user permission
    user_agrees = post.user.custom_fields['archive_permission'] != false
    
    # Rule 2: Minimum age (e.g., 6 months)
    minimum_age = SiteSetting.archiving_minimum_age_months.months.ago
    old_enough = post.created_at < minimum_age
    
    # Rule 3: Not tagged as private/draft
    # topic = post.topic
    # no_private_tags = !topic.tags.pluck(:name).intersect?(
    #   SiteSetting.archive_exclude_tags.split('|')
    # )
    
    user_agrees && old_enough #&& no_private_tags
  end
  
  def self.should_archive_to_git?(post)
    # Git archive is more permissive
    post.user.custom_fields['archive_permission'] != false
  end
  
  def self.add_archive_link_to_post(post, urls)
    return if urls.empty?
    
    # Don't modify if already has archive section
    return if post.raw.include?('<!-- ARCHIVE_LINKS -->')
    
    links_html = <<~HTML
      <!-- ARCHIVE_LINKS -->
      <div class="archive-links">
        <hr>
        <h4>📁 Archived Copies</h4>
    HTML
    
    if urls[:archive_org]
      links_html += "<p>• <a href='#{urls[:archive_org]}'>Permanent Archive (Archive.org)</a></p>"
    end
    
    if urls[:git]
      links_html += "<p>• <a href='#{urls[:git]}'>Git Archive</a></p>"
    end
    
    links_html += "</div>"
    
    # Update post
    new_raw = post.raw + "\n\n" + links_html
    post.revise(Discourse.system_user, { raw: new_raw }, skip_validations: true)
  end
end
