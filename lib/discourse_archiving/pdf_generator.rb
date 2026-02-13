module DiscourseArchiving
  class PdfGenerator
    def self.generate(post, filename)
      # Use headless Chrome via Puppeteer/Ruby
      # or wkhtmltopdf, or Prawn
      
      # TODO path in app and .gitignore it
      filepath = "/tmp/#{filename}"
      
      # Option 1: Using Discourse's built-in route
      # (Discourse can render posts as PDF via /raw/:post_id)
      html_content = generate_html(post)
      
      # Use wkhtmltopdf if installed
      # system("wkhtmltopdf - - '#{filepath}'", in: [:child, html_content])
      
      # For now, create a simple PDF with Prawn
      require 'prawn'
      
      Prawn::Document.generate(filepath) do |pdf|
        pdf.text post.topic.title, size: 20, style: :bold
        pdf.move_down 10
        pdf.text "by #{post.user.username}", size: 10
        pdf.text "Posted: #{post.created_at.strftime('%B %d, %Y')}", size: 10
        pdf.move_down 20
        
        # Convert cooked content to plain text
        cooked = PrettyText.cook(post.raw)
        text = Nokogiri::HTML(cooked).text
        
        pdf.text text, size: 12
        
        # Add footer with metadata
        pdf.repeat(:all) do
          pdf.bounding_box([pdf.bounds.left, pdf.bounds.bottom + 25],
                          width: pdf.bounds.width) do
            pdf.stroke_horizontal_rule
            pdf.move_down 3
            pdf.text "Source: #{Discourse.base_url}/t/#{post.topic.slug}/#{post.topic.id}", 
                    size: 8
            pdf.text "Archived: #{Time.now.utc.iso8601}", size: 8
            pdf.text "Post ID: #{post.id}", size: 8
          end
        end
      end
      
      filepath
    end
    
    private
    
    def self.generate_html(post)
      # Generate HTML for PDF conversion
      <<~HTML
        <!DOCTYPE html>
        <html>
        <head>
          <meta charset="UTF-8">
          <title>#{post.topic.title}</title>
          <style>
            body { font-family: sans-serif; max-width: 800px; margin: 0 auto; padding: 20px; }
            .meta { color: #666; font-size: 0.9em; margin-bottom: 20px; }
            .content { line-height: 1.6; }
          </style>
        </head>
        <body>
          <h1>#{post.topic.title}</h1>
          <div class="meta">
            by #{post.user.username} • #{post.created_at.strftime('%B %d, %Y')}
          </div>
          <div class="content">
            #{PrettyText.cook(post.raw)}
          </div>
          <hr>
          <div class="footer">
            <small>Archived from: #{Discourse.base_url}/t/#{post.topic.slug}/#{post.topic.id}</small>
          </div>
        </body>
        </html>
      HTML
    end
  end
end
