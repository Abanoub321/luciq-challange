# frozen_string_literal: true
if defined?(Rails.application) && Rails.respond_to?(:periodically)
  Rails.periodically(every: "5m") do
    SyncCountsJob.perform_later
  end
  Rails.periodically(every: "1h") do
    ReconcileCountsJob.perform_later
  end
end
