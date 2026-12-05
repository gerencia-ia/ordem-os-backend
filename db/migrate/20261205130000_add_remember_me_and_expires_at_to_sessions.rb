# frozen_string_literal: true

class AddRememberMeAndExpiresAtToSessions < ActiveRecord::Migration[8.0]
  def change
    add_column :sessions, :remember_me, :boolean, null: false, default: false
    add_column :sessions, :expires_at, :datetime
    add_index :sessions, :expires_at
  end
end
