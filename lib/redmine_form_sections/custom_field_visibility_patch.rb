module RedmineFormSections
  # Custom fields listed in the plugin settings are visible to administrators only.
  # Redmine uses visible_by? to build the issue view, the edit form and the API,
  # so non-admins neither see nor submit these fields.
  module CustomFieldVisibilityPatch
    def self.admin_only_ids
      Array(Setting.plugin_redmine_form_sections['admin_only_field_ids']).map(&:to_i).reject(&:zero?)
    end

    def visible_by?(project, user = User.current)
      return false if CustomFieldVisibilityPatch.admin_only_ids.include?(id) && !user&.admin?

      super
    end
  end
end
