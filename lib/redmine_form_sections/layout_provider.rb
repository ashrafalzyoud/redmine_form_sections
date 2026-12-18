require 'yaml'

module RedmineFormSections
  class LayoutProvider
    COLUMN_COUNTS = (1..4).freeze

    class InvalidConfiguration < StandardError
      attr_reader :translation_key, :interpolation

      def initialize(translation_key, **interpolation)
        @translation_key = translation_key
        @interpolation = interpolation

        super(translation_key.to_s)
      end
    end

    # True when the plugin applies to the project: either the global
    # "all projects" setting is on, or the project module is enabled.
    def self.enabled_for?(project)
      return false unless project

      Setting.plugin_redmine_form_sections['all_projects'].to_s == '1' ||
        project.module_enabled?('redmine_form_sections')
    end

    def self.for_issue(issue)
      yaml_text = Setting.plugin_redmine_form_sections['layouts_yaml']
      sections = parse_config(yaml_text)&.dig('trackers', issue.tracker_id.to_i)
      return unless sections

      # Former les paires historiques indépendamment des champs visibles dans la vue.
      full_width_ids = legacy_full_width_ids(legacy_sections(sections))

      normalize_sections(sections, full_width_ids)
    end

    def self.legacy_sections(sections)
      sections.select { |section| section.key?('left') }
    end

    def self.legacy_trackers(config)
      trackers = config&.fetch('trackers') || {}
      trackers.transform_values { |sections| legacy_sections(sections) }.reject { |_, sections| sections.empty? }
    end

    def self.legacy_full_width_ids(sections)
      ids = sections.flat_map { |section| section['left'] + (section['right'] || []) }.uniq
      return [] if ids.empty?

      IssueCustomField.where(id: ids).select(&:full_width_layout?).map(&:id)
    end

    def self.normalize_sections(sections, full_width_ids)
      sections.map do |section|
        section.key?('rows') ? section : legacy_section_to_rows(section, full_width_ids)
      end
    end

    def self.parse_config(yaml_text)
      parse_config!(yaml_text)
    rescue InvalidConfiguration
      nil
    end

    def self.parse_config!(yaml_text)
      unless yaml_text.is_a?(String)
        raise InvalidConfiguration.new(:error_rfs_yaml_not_text)
      end

      if yaml_text.strip.empty?
        raise InvalidConfiguration.new(:error_rfs_yaml_empty)
      end

      begin
        config = YAML.safe_load(yaml_text)
      rescue Psych::Exception => e
        raise InvalidConfiguration.new(
          :error_rfs_yaml_syntax,
          details: e.message
        )
      end

      unless config.is_a?(Hash) && config['trackers'].is_a?(Hash)
        raise InvalidConfiguration.new(:error_rfs_yaml_missing_trackers)
      end

      config['trackers'].each do |tracker_id, sections|

        unless tracker_id.is_a?(Integer) && tracker_id.positive?
          raise InvalidConfiguration.new(
            :error_rfs_yaml_invalid_tracker,
            tracker_id: tracker_id.inspect
          )
        end

        unless sections.is_a?(Array)
          raise InvalidConfiguration.new(
            :error_rfs_yaml_invalid_sections,
            tracker_id: tracker_id
          )
        end

        field_ids = sections.each_with_index.flat_map do |section, index|

          unless section.is_a?(Hash) &&
                 section['title'].is_a?(String) &&
                 !section['title'].strip.empty?

            raise InvalidConfiguration.new(
              :error_rfs_yaml_missing_title,
              tracker_id: tracker_id,
              index: index + 1
            )
          end

          row_layout = section.key?('columns') || section.key?('rows')
          allowed_keys = row_layout ? %w[title columns rows] : %w[title left right]
          unknown_keys = section.keys - allowed_keys

          unless unknown_keys.empty?
            raise InvalidConfiguration.new(
              :error_rfs_yaml_unknown_section_key,
              tracker_id: tracker_id,
              title: section['title'],
              key: unknown_keys.first.to_s
            )
          end

          fields = row_layout ? validate_rows!(section, tracker_id) : validate_columns!(section, tracker_id)

          # Ne pas accepter une section sans aucun champ configuré.
          if fields.empty?
            raise InvalidConfiguration.new(
              :error_rfs_yaml_empty_section,
              tracker_id: tracker_id,
              title: section['title']
            )
          end
          fields
        end

        # Rechercher un identifiant présent plusieurs fois.
        grouped_ids = field_ids.group_by(&:itself)

        duplicate_id = grouped_ids.find do |_id, occurrences|
          occurrences.length > 1
        end&.first

        if duplicate_id
          raise InvalidConfiguration.new(
            :error_rfs_yaml_duplicate_field,
            tracker_id: tracker_id,
            field_id: duplicate_id
          )
        end
      end

      config
    end

    def self.validate_columns!(section, tracker_id)
      unless section.key?('left')
        raise InvalidConfiguration.new(:error_rfs_yaml_left_required, tracker_id: tracker_id, title: section['title'])
      end

      columns = section.key?('right') ? %w[left right] : %w[left]
      columns.flat_map do |column|
        fields = section[column]
        unless fields.is_a?(Array) && fields.all? { |id| id.is_a?(Integer) && id.positive? }
          raise InvalidConfiguration.new(
            :error_rfs_yaml_invalid_column, tracker_id: tracker_id, title: section['title'], column: column
          )
        end
        fields
      end
    end

    def self.validate_rows!(section, tracker_id)
      columns = section['columns']
      rows = section['rows']
      unless columns.is_a?(Integer) && COLUMN_COUNTS.cover?(columns) && rows.is_a?(Array) &&
             rows.all? { |row| row.is_a?(Array) && row.size == columns &&
                        row.all? { |id| id.nil? || (id.is_a?(Integer) && id.positive?) } }
        raise InvalidConfiguration.new(:error_rfs_yaml_invalid_rows, tracker_id: tracker_id, title: section['title'])
      end

      rows.flatten.compact
    end

    def self.legacy_section_to_rows(section, full_width_ids)
      left_wide, left = section['left'].partition { |id| full_width_ids.include?(id) }
      right_wide, right = (section['right'] || []).partition { |id| full_width_ids.include?(id) }
      columns = section.key?('right') ? 2 : 1
      rows = if columns == 2
               Array.new([left.size, right.size].max) { |index| [left[index], right[index]] }
             else
               left.map { |id| [id] }
             end
      wide_rows = (left_wide + right_wide).map { |id| columns == 2 ? [id, nil] : [id] }

      { 'title' => section['title'], 'columns' => columns, 'rows' => rows + wide_rows }
    end

    private_class_method :validate_columns!, :validate_rows!, :legacy_section_to_rows
  end
end
