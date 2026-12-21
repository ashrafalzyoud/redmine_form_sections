# Plugin layouts are stored in the settings table. On MySQL the "value" column
# is TEXT (64 KB), which is too small once many trackers have long layouts.
class EnlargeSettingsValueColumn < ActiveRecord::Migration[5.2]
  def up
    return unless connection.adapter_name =~ /mysql|trilogy/i

    change_column :settings, :value, :text, limit: 16_777_215
  end

  def down
    # Not reverted: shrinking the column could truncate saved layouts.
  end
end
