get 'redmine_form_sections/export',
    to: 'redmine_form_sections_settings#export',
    as: :rfs_export

get 'redmine_form_sections/migration',
    to: 'redmine_form_sections_settings#migration',
    as: :rfs_migration

post 'redmine_form_sections/migration',
     to: 'redmine_form_sections_settings#migrate',
     as: :rfs_migrate

# Éditeur graphique des sections.
get 'redmine_form_sections/editor',
    to: 'redmine_form_sections_editor#index',
    as: :rfs_editor

patch 'redmine_form_sections/editor',
      to: 'redmine_form_sections_editor#update',
      as: :rfs_editor_save

patch 'redmine_form_sections/editor/copy',
      to: 'redmine_form_sections_editor#copy',
      as: :rfs_editor_copy

# Decorative images (logo, watermark) used by the form and issue view themes.
get 'redmine_form_sections/images/:name',
    to: 'redmine_form_sections_assets#show',
    as: :rfs_image,
    constraints: { name: /logo|watermark/ }
