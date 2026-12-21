require 'digest'

class RedmineFormSectionsEditorController < ApplicationController
  layout 'admin'

  before_action :require_admin
  require_sudo_mode :update, :copy

  def index
    @trackers = Tracker.order(:position, :id)
    yaml_text = Setting.plugin_redmine_form_sections['layouts_yaml']
    config = RedmineFormSections::LayoutProvider.parse_config(yaml_text)
    @invalid_saved_yaml = config.nil?

    # Rechercher le tracker sélectionné.
    @tracker = @trackers.find do |tracker|
      tracker.id.to_s == params[:tracker_id].to_s
    end

    return unless @tracker

    sections = config&.dig('trackers', @tracker.id) || []
    @migration_required = RedmineFormSections::LayoutProvider.legacy_sections(sections).any?
    return if @migration_required

    # Champs personnalisés associés au tracker sélectionné.
    @available_fields = @tracker.custom_fields.order(:position, :id)

    # Identifier la version de la configuration actuellement affichée.
    @yaml_fingerprint = Digest::SHA256.hexdigest(yaml_text.to_s)

    # Identifiants des champs déclarés dans les sections.
    configured_ids = sections.flat_map { |section| section.fetch('rows').flatten.compact }.uniq

    # Champs associés au tracker mais absents des sections.
    @unclassified_fields = @available_fields.reject do |field|
      configured_ids.include?(field.id)
    end

    # Retrouver les champs configurés qui existent dans Redmine.
    configured_fields = IssueCustomField
      .where(id: configured_ids)
      .index_by(&:id)

    # Réunir les champs configurés et les champs disponibles.
    available_fields_by_id = @available_fields.index_by(&:id)

    @fields_by_id = configured_fields.merge(available_fields_by_id)

    # Identifier les champs associés au tracker.
    @available_field_ids = available_fields_by_id.keys

    # Identifier les champs configurés en pleine largeur.
    @full_width_field_ids = @fields_by_id.values
      .select(&:full_width_layout?)
      .map(&:id)
    @sections = RedmineFormSections::LayoutEditor.dedicate_full_width_rows(sections, @full_width_field_ids)
    @dedicated_full_width_rows = @sections != sections
  end

  def update
    # Vérifier que le tracker existe.
    tracker = Tracker.find_by(id: params[:tracker_id])
    return render_404 unless tracker

    # Récupérer les paramètres actuels du plugin.
    settings = Setting.plugin_redmine_form_sections.deep_dup
    yaml_text = settings['layouts_yaml']

    # Vérifier que la configuration n'a pas changé
    # depuis son chargement dans l'éditeur.
    current_fingerprint = Digest::SHA256.hexdigest(yaml_text.to_s)

    if params[:yaml_fingerprint].to_s != current_fingerprint
      flash[:error] = l(:error_rfs_editor_configuration_changed)

      return redirect_to rfs_editor_path(tracker_id: tracker.id)
    end

    # Récupérer la disposition complète transmise par l'éditeur.
    sections = JSON.parse(params[:sections_json].to_s)

    unless sections.is_a?(Array)
      flash[:error] = l(:error_rfs_editor_invalid_layout)

      return redirect_to rfs_editor_path(tracker_id: tracker.id)
    end

    # Construire et valider le nouveau YAML.
    new_yaml = RedmineFormSections::LayoutEditor.build_yaml(
      yaml_text: yaml_text,
      tracker_id: tracker.id,
      sections: sections
    )

    # Enregistrer uniquement le YAML du plugin.
    settings['layouts_yaml'] = new_yaml

    Setting.plugin_redmine_form_sections = settings

    flash[:notice] = l(:notice_successful_update)

    redirect_to rfs_editor_path(tracker_id: tracker.id)

  rescue JSON::ParserError

    flash[:error] = l(:error_rfs_editor_invalid_data)

    redirect_to rfs_editor_path(tracker_id: params[:tracker_id])

  rescue RedmineFormSections::LayoutProvider::InvalidConfiguration => e

    flash[:error] = I18n.t(
      e.translation_key,
      **e.interpolation
    )

    redirect_to rfs_editor_path(tracker_id: params[:tracker_id])
  end

  # Copy the saved layout of one tracker to other trackers.
  def copy
    source = Tracker.find_by(id: params[:tracker_id])
    return render_404 unless source

    targets = Tracker.where(id: Array(params[:target_ids]).map(&:to_i)).where.not(id: source.id).to_a
    if targets.empty?
      flash[:error] = l(:error_rfs_editor_copy_no_target)
      return redirect_to rfs_editor_path(tracker_id: source.id)
    end

    settings = Setting.plugin_redmine_form_sections.deep_dup
    yaml_text = settings['layouts_yaml']
    config = RedmineFormSections::LayoutProvider.parse_config(yaml_text)
    sections = config&.dig('trackers', source.id) || []
    if config.nil? || sections.empty? || RedmineFormSections::LayoutProvider.legacy_sections(sections).any?
      flash[:error] = l(:error_rfs_editor_copy_no_source)
      return redirect_to rfs_editor_path(tracker_id: source.id)
    end

    copied = 0
    targets.each do |target|
      allowed = target.custom_field_ids
      adapted = sections.map do |section|
        rows = section.fetch('rows').map { |row| row.map { |id| allowed.include?(id) ? id : nil } }
        section.merge('rows' => rows.reject { |row| row.compact.empty? })
      end
      # A section needs at least one field: drop sections that end up empty for this tracker.
      adapted = adapted.reject { |section| section['rows'].empty? }
      next if adapted.empty?

      yaml_text = RedmineFormSections::LayoutEditor.build_yaml(
        yaml_text: yaml_text, tracker_id: target.id, sections: adapted
      )
      copied += 1
    end

    if copied.zero?
      flash[:error] = l(:error_rfs_editor_copy_nothing_applicable)
      return redirect_to rfs_editor_path(tracker_id: source.id)
    end

    settings['layouts_yaml'] = yaml_text
    Setting.plugin_redmine_form_sections = settings
    flash[:notice] = l(:notice_rfs_editor_copied, count: copied)
    redirect_to rfs_editor_path(tracker_id: source.id)
  rescue RedmineFormSections::LayoutProvider::InvalidConfiguration => e
    flash[:error] = I18n.t(e.translation_key, **e.interpolation)
    redirect_to rfs_editor_path(tracker_id: params[:tracker_id])
  rescue ActiveRecord::ValueTooLong
    flash[:error] = l(:error_rfs_editor_too_long)
    redirect_to rfs_editor_path(tracker_id: params[:tracker_id])
  end

end
