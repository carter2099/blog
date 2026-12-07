require "test_helper"

class PurgeUnconfirmedSubscribersJobTest < ActiveJob::TestCase
  test "deletes only unconfirmed subscribers past the TTL" do
    stale_id = subscribers(:stale).id
    survivors = %i[confirmed old_confirmed pending lapsed stale_but_resent].index_with { |name| subscribers(name).id }

    PurgeUnconfirmedSubscribersJob.perform_now

    assert_not Subscriber.exists?(stale_id)
    survivors.each { |name, id| assert Subscriber.exists?(id), "#{name} should survive the purge" }
  end

  test "is scheduled hourly in production" do
    tasks = ActiveSupport::ConfigurationFile.parse(Rails.root.join("config/recurring.yml")).fetch("production")

    assert_equal "PurgeUnconfirmedSubscribersJob", tasks.dig("purge_unconfirmed_subscribers", "class")
  end
end
