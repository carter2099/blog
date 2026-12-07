class AddConfirmationSentAtToSubscribers < ActiveRecord::Migration[8.1]
  def change
    add_column :subscribers, :confirmation_sent_at, :datetime
    add_index :subscribers, :confirmation_sent_at

    reversible do |dir|
      # Existing unconfirmed rows were emailed when created (updated_at == created_at for them);
      # backfill so resubmissions of those addresses are throttled too.
      dir.up { execute "UPDATE subscribers SET confirmation_sent_at = updated_at WHERE confirmed_at IS NULL" }
    end
  end
end
