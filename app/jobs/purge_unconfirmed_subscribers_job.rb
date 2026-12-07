class PurgeUnconfirmedSubscribersJob < ApplicationJob
  queue_as :default

  def perform
    purged = Subscriber.stale_unconfirmed.delete_all
    Rails.logger.info("Purged #{purged} unconfirmed subscribers") if purged.positive?
  end
end
