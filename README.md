# Redmine Form Sections

[🇫🇷 Documentation en français](README.fr.md)

Redmine Form Sections organizes custom fields when creating, editing, and viewing Redmine issues.

It groups custom fields into named sections with explicit rows and one to four columns per section.

**The plugin only affects custom fields.** Native Redmine attributes, the description, and attachments retain their usual layout.

## Features

- Configure one layout per tracker for all three issue views using a built-in visual editor.
- Create, rename, and delete sections; reorder sections with drag and drop.
- Arrange custom fields in rows of one to four cells and place them by drag and drop or with the positioning dialog.
- Find unclassified fields using a search box.
- Long notes in the issue view keep the normal card size with the label above the text and are shortened with a "show more" button when they overflow.
- Plugin settings: "Enable on all projects" applies the sections everywhere without enabling the module project by project.
- Plugin settings: choose custom fields that only administrators can see and edit (enforced server-side through Redmine's field visibility).
- In the visual editor, a saved tracker layout can be copied to several other trackers at once (fields not belonging to a target tracker are skipped).
- In the edit form, required fields left empty are highlighted; in the issue view, empty fields are muted when the filter is off.
- Light panel with a logo header and a faint watermark (replace the PNGs in `assets/images/`; they are served by the plugin itself), centered navy section titles with gold accents and white field cards with a hover/focus effect, shared by the edit form and the issue view (colors are CSS variables in `_theme.css.erb`).
- Enable the plugin independently for each project.
- Responsive columns driven by the real panel width (container queries): 4 columns become 2, then 1, as the screen narrows or the browser zooms in.
- Hide empty fields on the issue view with an optional filter (off by default).
- Validate configuration before saving and detect concurrent edits.
- View, edit, and export the YAML configuration when advanced access is needed.
- Use the administration interface in French, English or Arabic (right-to-left layouts supported).

The plugin rearranges fields already present in each view. Redmine continues to manage their definitions and values.

## Visual overview

### Native Redmine form

By default, Redmine arranges custom fields in two columns according to their configured order.

![Native Redmine form](docs/images/form-native.png)

### Issue organized with Redmine Form Sections

Each section can use a different number of columns. This issue shows a four-column section with a free cell and a full-width field below the grid.

![Issue with a four-column section in the standard theme](docs/images/issue-show-4-columns-en.png)

### Compatibility with Redmine themes

The layout was checked on Redmine 7.0.3 with the default theme and Modern Redmine Theme.

![Form with a dark theme](docs/images/form-sections-dark.png)

### The filter on the issue view

**Filter enabled**

![Issue view with the checkbox checked and empty fields hidden](docs/images/issue-show-filter-enabled-en.png)

**Filter disabled (default, all fields shown)**

![Issue view with the checkbox unchecked and empty fields visible](docs/images/issue-show-filter-disabled-en.png)

### Visual editor preview

![Visual layout editor](docs/images/visual-editor-en.png)

## Compatibility

Plugin version: **1.2.0**

| Redmine version | Validation performed |
| --- | --- |
| **4.1.2** | Targeted checks of YAML conversion, the visual editor, and issue creation, editing, and viewing. |
| **7.0.3** | Automated tests and browser checks, including the visual editor, project activation, and issue forms with a status change. |

Compatibility with Redmine 4.2.x and other versions remains to be verified for the full set of features described here.

## Installation and quick start

Only the `redmine_form_sections` plugin directory is needed. No separate visual-editor plugin or database migration is required.

1. Copy the `redmine_form_sections` directory into Redmine's `plugins` directory.
2. Restart Redmine.
3. In **Administration > Plugins**, check that "Redmine Form Sections" appears in the list.
4. Open **Administration > Form Sections** and save a layout for a tracker.
5. [Enable the module](#enable-for-an-individual-project) in each relevant project.
6. Open an issue with the configured tracker in that project to see the sections.

### Enable for an individual project

1. Open the project.
2. Go to **Settings > Modules**.
3. Enable **Form Sections** (the name depends on the interface language).
4. Save the settings.

On a fresh installation, the configuration is empty (`trackers: {}`). Enabling the module alone leaves issues in their native layout. Each tracker has one layout shared by all projects where the module is enabled. Disabling the module for one project restores its native layout and preserves the saved configuration and field values.

## Issue layout

The module must be enabled in the project, and the tracker must have a valid layout with at least one section. The same layout applies when creating, editing, and viewing issues. When no layout applies, Redmine uses its native layout.

Section headings are displayed in uppercase. Their saved text is preserved.

### Creating and editing issues

- Ordinary fields are displayed row by row, from left to right. An empty cell or a field that Redmine omits leaves its slot in a row that still contains other fields. On narrow screens the cells stack in the same order.
- Fields present in the form that are unassigned go into a final "Other fields" section. A section with no fields present is omitted.
- The plugin moves the controls generated by Redmine, including rich-text editors. Redmine still manages field availability for the project and tracker, permissions, validation, and saving field values.

### Viewing issues

- Sections take the place of the ordinary custom fields block, above the description. They contain only the fields Redmine has already rendered for the user. Visibility rules, labels, links, and value formatting are preserved.
- Ordinary fields follow the configured layout and full-width fields appear below their section's columns. An empty full-width field omitted by Redmine stays absent. Rendered fields that are unassigned go into "Other fields".
- **Hide empty fields** is unchecked by default. When checked, it hides empty fields and sections with no remaining visible fields. A value of `0`, "No", or a visible image counts as filled in.
- Uncheck the box to show hidden fields without reloading the page. The box remains available even if all sections are hidden. Each new visit resets the filter to unchecked, without saving a preference.

## Administration

### Visual editor

The **visual editor has been included in Redmine Form Sections since version 1.0.0**. No additional plugin is needed.

Open **Administration > Form Sections** to configure the sections for a tracker without editing YAML manually.

1. Select a tracker in the toolbar. Use **+** at the desired position to insert a section. It starts with two columns and the title is ready to edit. Drag a section by its handle to reorder it.
2. Choose **1 to 4 columns** for the section. Increasing the count adds empty cells on the right. To reduce it, first clear the cells in the columns to remove, including any unknown field references. The help icon explains why a reduction is blocked.
3. Drag a field from **Unclassified fields**, or move it from another cell, to a free cell. Drop it at the end of the section to create a row in the chosen column. The positioning button on each card opens a dialog with available destinations.
4. Use the row controls to move or delete a row. Known fields from a deleted row or section return to **Unclassified fields**, which can be searched by name or ID. On wide screens the panel follows the page as you scroll. Full-width fields can be reordered in their own area below the grid.
5. Select **Save** to apply the layout for this tracker, or **Cancel** to restore its saved layout. If validation fails, the editor keeps the draft and identifies the sections to fix. The editor warns before switching trackers with unsaved changes. It also detects changes made to the saved configuration since the editor was opened.

The section and field names shown in the screenshot come from the Redmine instance and may differ from the interface language.

### Advanced YAML configuration

You can view, edit, and export the same configuration as YAML through **Administration > Plugins > Redmine Form Sections > Configure**.

The visual editor also provides a secondary link to **YAML configuration (advanced)**.

![Advanced YAML configuration](docs/images/configuration-yaml-en.png)

Both interfaces use the same saved configuration. Invalid YAML is rejected on save and the interface displays the error. If invalid configuration is already stored in the database, issues use the native Redmine layout. The visual editor displays a warning and blocks saving until the YAML is corrected in the plugin settings.

### Resetting the configuration

- **For one tracker**, remove all of its sections in the visual editor and save. In YAML, remove the tracker entry or give it an empty list, such as `1: []`.
- **For all trackers**, save `trackers: {}` in the advanced YAML settings. In the visual editor, remove the sections and save for each configured tracker.

The next time an affected issue is created, edited, or viewed, it uses the native Redmine layout. You can create a new layout using either interface.

### Exporting the configuration

The administration interface lets you download the YAML configuration.

Only Redmine administrators can export it.

## Upgrading

Before upgrading, we recommend that you:

1. Check that the new plugin version is compatible with your Redmine version.
2. Export the YAML configuration from **Administration > Plugins > Redmine Form Sections > Configure** if your installed version offers an export.
3. Back up the currently installed plugin directory.
4. Plan for a Redmine restart.

### Procedure for upgrading from 1.1.0

1. Stop the affected Redmine instances using your usual operational procedure.
2. Replace the `plugins/redmine_form_sections` directory with the new version, keeping exactly the same directory name.
3. Restart Redmine.
4. In **Administration > Plugins**, verify that the expected version is detected and that only one Redmine Form Sections plugin is installed.
5. Verify that the existing YAML configuration is preserved and issues display correctly. If a layout still uses the historical format, the visual editor shows how to start the conversion.

### Preserving the configuration

Valid YAML saved from the administration interface is stored in Redmine's database settings and is preserved when you replace the plugin files.

The old `config/form_layouts.yml` file has been removed. It no longer provides initial or fallback configuration. If your layouts were defined only in this file, keep a copy before upgrading, then paste its contents into the advanced YAML settings and save.

### Environments with multiple application servers

When multiple application servers share the `plugins` directory (for example, over NFS), deploy the plugin files only once to the shared storage.

However, all application instances must be restarted to load the new version.

### Database schema and YAML conversion

Upgrading the plugin requires no database schema migration. Historical `left` / `right` layouts still apply when displaying issues. The visual editor requires explicit conversion to `rows` before a historical tracker layout can be edited. Keep an export of the original YAML before the first conversion or save in `rows` format.

### Rollback to 1.1.0

Replacing the plugin files leaves the saved YAML in the database. Version 1.1.0 only supports `left` / `right` and rejects the entire configuration if it contains any `rows` sections.

1. Export the current configuration and keep that export separately so you can restore it later.
2. If the configuration contains `rows` sections, open the advanced YAML settings while 1.2.0 is still active. Paste and save the compatible export made before switching to `rows`. This restores the layouts as they were at the time of that export.
3. Restore the 1.1.0 plugin directory and restart the affected Redmine instances.
4. Check the layouts when creating, editing, and viewing issues.

## Advanced administration

### Activation

Layouts are configured per tracker. Enable the module in each project where the layout should apply.

#### Enable by default for new projects

Go to **Administration > Settings > Projects** and select **Form Sections** under **Default enabled modules for new projects**. Save the settings.

**This only applies to newly created projects.** Existing projects are not changed.

#### Enable for all existing projects

An administrator can enable the module on every existing project using the Redmine Rails runner. This is preferable to directly inserting records into the database: it uses Redmine's built-in `Project#enable_module!` method, keeps other modules enabled, and skips projects where the module is already active.

**1. Preview how many projects would be affected (read-only):**

```bash
RAILS_ENV=production bundle exec rails runner '
  name = "redmine_form_sections"
  total = Project.count
  missing = 0
  Project.find_each { |project| missing += 1 unless project.module_enabled?(name) }
  puts "#{missing} of #{total} projects require activation"
'
```

**2. After reviewing the result and backing up the database, activate the module:**

```bash
RAILS_ENV=production bundle exec rails runner '
  name = "redmine_form_sections"
  updated = 0
  Project.find_each do |project|
    next if project.module_enabled?(name)
    project.enable_module!(name)
    updated += 1
  end
  puts "Module enabled for #{updated} projects"
'
```

Run these commands from the Redmine application directory, with the same Ruby environment used by Redmine. For Docker installations, run the Rails runner inside the Redmine application container instead. Test the operation on a non-production environment first.

The command includes all existing projects, including archived or closed ones. It does **not** configure the default for future projects; use the previous setting for that.

### Disabling the plugin

Disabling the module preserves the saved section layout.

#### Disable the module for an individual project

1. Open the project.
2. Go to **Settings > Modules**.
3. Uncheck **Form Sections**.
4. Save the settings.

The project immediately returns to Redmine's native layout when creating, editing, and viewing issues.

#### Disable the module for all existing projects

An administrator can disable the module for all existing projects using the Redmine Rails runner.

**1. Check how many projects are affected (read-only):**

```bash
RAILS_ENV=production bundle exec rails runner '
  name = "redmine_form_sections"
  count = EnabledModule.where(name: name).count
  puts "Module enabled for #{count} projects"
'
```

**2. After reviewing the result and backing up the database, disable the module:**

```bash
RAILS_ENV=production bundle exec rails runner '
  name = "redmine_form_sections"
  updated = 0

  Project.find_each do |project|
    next unless project.module_enabled?(name)

    project.disable_module!(name)
    updated += 1
  end

  puts "Module disabled for #{updated} projects"
'
```

Run these commands from the Redmine application directory, using the appropriate Ruby environment. For Docker installations, run the Rails runner inside the Redmine application container.

To prevent automatic activation in newly created projects, also go to **Administration > Settings > Projects** and uncheck **Form Sections** from the default enabled modules.

Disabling the module preserves the YAML configuration and does not delete any custom fields. The module can be re-enabled later without recreating the sections.

### Uninstalling

To completely uninstall Redmine Form Sections:

1. Export the YAML configuration from **Administration > Plugins > Redmine Form Sections > Configure**.
2. Back up the database.
3. Disable the module for existing projects, as described above.
4. Remove **Form Sections** from the default enabled modules for new projects.
5. Stop Redmine.
6. Remove the `plugins/redmine_form_sections` directory.
7. Restart Redmine.

For Docker installations, also remove the plugin volume mapping from the Docker Compose configuration before recreating the container.

The plugin does not use database migrations, so no migration rollback is required.

Uninstalling the plugin does not delete Redmine projects, issues, or custom fields.

Previously saved plugin settings may remain in the database. This procedure intentionally preserves them to facilitate a future reinstallation.

## Configuration reference (YAML)

For everyday administration, use **Administration > Form Sections** and its visual editor. The following reference describes the YAML format used by the plugin, which is also available through **Administration > Plugins > Redmine Form Sections > Configure**.

The plugin uses the configuration stored in its settings. A tracker's layout is shared by the projects where the module is enabled.

### Configuration example

```yaml
trackers:
  1:
    - title: "Application"
      columns: 4
      rows:
        - [1, 5, null, 7]
        - [2, null, 6, null]

    - title: "Client"
      columns: 1
      rows:
        - [3]
        - [4]
```

`trackers` maps each layout to a Redmine tracker ID. A section’s `columns` value is an integer from `1` to `4`. The order of `rows` controls the display order. Each row contains one cell per column, from left to right. A cell contains a Redmine custom field ID or `null` for an empty slot.

### Finding a custom field ID

In Redmine:

1. Go to **Administration > Custom fields**.
2. Select the relevant custom field.
3. Find its ID in the URL.

Example:

`https://redmine.example.com/custom_fields/123/edit`

In this example, the custom field ID is `123`.

### Historical layouts

A document can contain both historical `left` / `right` sections and `rows` sections. Both work in issue views. Installation, upgrade and restart leave the saved YAML intact. The visual editor requires conversion for any tracker with at least one historical section.

To convert, open **Administration > Plugins > Redmine Form Sections > Configure** and select **Convert historical layouts**. You can also follow the link shown in the editor for an affected tracker. On the confirmation page, review the affected trackers and export the original YAML before confirming. One operation converts all historical sections, including those for missing trackers, and preserves sections already in `rows`. YAML formatting may change and comments may be removed. Keep the export for [rollback to 1.1.0](#rollback-to-110).

Each section needs a non-empty title and at least one custom field. A field ID may appear only once per tracker.

### Full-width custom fields

The plugin respects Redmine's native option for displaying a custom field at full width.

When a custom field is configured as full-width in Redmine:

- Store its ID in `rows`. The editor saves full-width fields on dedicated rows, with the ID in the first cell. No additional YAML property is needed. Migration uses the same convention for full-width fields in historical sections.
- It is displayed below the section's columns, across the available width.
- If it is not declared in any section, it appears at the end of the automatic "Other fields" section.
- If a section contains only full-width fields, no unnecessary column structure is created.

## Tests

The Ruby and Rails tests in `test/unit` and `test/integration` cover YAML validation, reset through both administration interfaces, save conflicts, export, and access restrictions. They also check the new and edit forms, switching trackers, the issue view HTML, and field permissions.

The JavaScript tests cover section planning, grouping with the Redmine 4.1.2 and 7.0.3 HTML structures, filtering, and fallback to the native layout. Run these from the plugin directory with Node.js installed for testing.

```bash
node test/javascript/section_layout_test.js
node test/javascript/issue_show_layout_test.js
```

The integration tests need a Redmine installation and a dedicated test database. The plugin can be installed and used in Redmine without Docker or Node.js.

## Current limitations

- Grouping fields in the issue views uses JavaScript. If the issue view has an unexpected HTML structure, it keeps the native Redmine layout.
- Appearance can vary by theme.

## Author

Julien Maisonnas

## License

Copyright (C) 2026 Julien Maisonnas

Redmine Form Sections is distributed under the terms of the GNU General Public License, version 2 or later (GPL-2.0-or-later).

See [LICENSE](LICENSE) for the full license text.
