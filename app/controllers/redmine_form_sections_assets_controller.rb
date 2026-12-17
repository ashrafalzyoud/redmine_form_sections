# Serves the plugin's decorative images, so they do not depend on Redmine mirroring plugin assets.
class RedmineFormSectionsAssetsController < ApplicationController
  IMAGES = {
    'logo' => 'form-sections-logo.png',
    'watermark' => 'form-sections-watermark.png'
  }.freeze

  def show
    file = IMAGES[params[:name].to_s]
    return render_404 unless file

    path = File.join(Redmine::Plugin.find(:redmine_form_sections).directory, 'assets', 'images', file)
    return render_404 unless File.file?(path)

    expires_in 7.days, public: false
    send_file path, type: 'image/png', disposition: 'inline'
  end
end
